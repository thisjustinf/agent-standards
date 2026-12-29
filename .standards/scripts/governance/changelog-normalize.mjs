#!/usr/bin/env node
// changelog-normalize - Convert standard-version output into lint-clean Markdown.
// Deterministic and idempotent: raw release sections are rewritten with
// 80-column wrapping and reference-style links; normalized sections are kept.

import fs from "node:fs";
import crypto from "node:crypto";

const file = process.argv[2];
if (!file) {
	console.error("usage: changelog-normalize.mjs <CHANGELOG.md>");
	process.exit(2);
}

const STANDARD_VERSION_URL =
	"https://github.com/conventional-changelog/standard-version";
const WIDTH = 80;
const VERSION_HEADING = /^#{2,3}\s+.*\(\d{4}-\d{2}-\d{2}\)\s*$/;

const canonicalHeader = [
	"# Changelog",
	"",
	"All notable changes to this project will be documented in this file. See",
	"[standard-version][standard-version] for commit guidelines.",
];

const definitions = new Map();
const definitionOrder = [];
const urlToLabel = new Map();

function sanitizeLabel(value) {
	const label = value
		.replace(/[^A-Za-z0-9._-]+/g, "-")
		.replace(/^-+|-+$/g, "");
	return label || "link";
}

function preferredLabelForUrl(url) {
	if (url === STANDARD_VERSION_URL) return "standard-version";
	let match = url.match(/\/compare\/(.+)$/);
	if (match) {
		const target = match[1].split("...").pop();
		if (target) return sanitizeLabel(target);
	}
	match = url.match(/\/commit\/([0-9a-fA-F]{7,40})/);
	if (match) return `commit-${match[1].slice(0, 7).toLowerCase()}`;
	match = url.match(/\/issues\/(\d+)/);
	if (match) return `issue-${match[1]}`;
	return `link-${crypto.createHash("sha1").update(url).digest("hex").slice(0, 8)}`;
}

function ensureUrlLabel(preferred, url) {
	if (urlToLabel.has(url)) return urlToLabel.get(url);
	let label = preferred;
	let n = 2;
	while (definitions.has(label) && definitions.get(label) !== url) {
		label = `${preferred}-${n}`;
		n += 1;
	}
	if (!definitions.has(label)) {
		definitions.set(label, url);
		definitionOrder.push(label);
	}
	urlToLabel.set(url, label);
	return label;
}

function convertInlineLinks(text) {
	return text.replace(
		/\[([^\]]+)\]\(([^)\s]+)(?:\s+"[^"]*")?\)/g,
		(_whole, labelText, url) => {
			const label = ensureUrlLabel(preferredLabelForUrl(url), url);
			return `[${labelText}][${label}]`;
		},
	);
}

function wrapBullet(text) {
	const tokens = text.trim().split(/\s+/);
	const lines = [];
	let current = "* ";
	for (const token of tokens) {
		if (current === "* " || current === "  ") {
			current += token;
		} else if (current.length + 1 + token.length <= WIDTH) {
			current += ` ${token}`;
		} else {
			lines.push(current);
			current = `  ${token}`;
		}
	}
	lines.push(current);
	for (const line of lines) {
		if (line.length > WIDTH) {
			throw new Error(`unable to wrap line within ${WIDTH} columns: ${line}`);
		}
	}
	return lines;
}

function parseVersionHeading(line) {
	const match = line.match(/^#{2,3}\s+(.+?)\s+\((\d{4}-\d{2}-\d{2})\)\s*$/);
	if (!match) throw new Error(`invalid version heading: ${line}`);
	const rest = match[1].trim();
	const date = match[2];

	let inline = rest.match(/^\[([^\]]+)\]\(([^)]+)\)$/);
	if (inline) {
		return { version: inline[1], date, url: inline[2] };
	}
	let reference = rest.match(/^\[([^\]]+)\]\[([^\]]+)\]$/);
	if (reference) {
		return {
			version: reference[1],
			date,
			referenceLabel: reference[2],
		};
	}
	if (/^\S+$/.test(rest)) {
		return { version: rest, date };
	}
	throw new Error(`unrecognized version heading: ${line}`);
}

function normalizeVersionHeading(line) {
	const parsed = parseVersionHeading(line);
	let label = null;
	if (parsed.url) {
		label = ensureUrlLabel(preferredLabelForUrl(parsed.url), parsed.url);
	} else if (parsed.referenceLabel) {
		label = parsed.referenceLabel;
		if (!definitions.has(label)) {
			throw new Error(`missing link definition for [${label}]`);
		}
	}
	const heading = label
		? `## [${parsed.version}][${label}] (${parsed.date})`
		: `## ${parsed.version} (${parsed.date})`;
	return { version: parsed.version, heading };
}

function normalizeBlock(blockLines) {
	const { version, heading } = normalizeVersionHeading(blockLines[0]);
	const sections = [];
	let currentSection = null;
	let currentBullet = null;

	const finishBullet = () => {
		if (currentBullet === null) return;
		if (!currentSection) {
			currentSection = { title: null, bullets: [] };
			sections.push(currentSection);
		}
		currentSection.bullets.push(currentBullet);
		currentBullet = null;
	};

	for (let i = 1; i < blockLines.length; i += 1) {
		const line = blockLines[i].trimEnd();
		if (!line.trim()) continue;
		if (/^###\s+/.test(line)) {
			finishBullet();
			let title = line.replace(/^###\s+/, "").trim();
			const suffix = ` (${version})`;
			if (title.endsWith(suffix)) title = title.slice(0, -suffix.length);
			currentSection = { title, bullets: [] };
			sections.push(currentSection);
			continue;
		}
		if (/^[*+-]\s+/.test(line)) {
			finishBullet();
			if (!currentSection) {
				currentSection = { title: null, bullets: [] };
				sections.push(currentSection);
			}
			currentBullet = line.replace(/^[*+-]\s+/, "").trim();
			continue;
		}
		if (currentBullet !== null) {
			currentBullet += ` ${line.trim()}`;
			continue;
		}
		throw new Error(`unexpected line in changelog block: ${line}`);
	}
	finishBullet();

	const out = [heading];
	for (const section of sections) {
		if (section.title) {
			out.push("", `### ${section.title} (${version})`);
		}
		if (section.bullets.length) {
			out.push("");
			for (const bullet of section.bullets) {
				const normalized = convertInlineLinks(
					bullet.replace(/\s+/g, " ").trim(),
				);
				out.push(...wrapBullet(normalized));
			}
		}
	}
	return out;
}

function main() {
	const input = fs.readFileSync(file, "utf8").replace(/\r\n?/g, "\n");
	const lines = input.split("\n");
	const bodyLines = [];

	for (const line of lines) {
		const match = line.match(/^\[([^\]]+)\]:\s*(\S+)\s*$/);
		if (match) {
			const label = match[1];
			const url = match[2].replace(/^<|>$/g, "");
			if (!definitions.has(label)) {
				definitions.set(label, url);
				definitionOrder.push(label);
			}
			if (!urlToLabel.has(url)) urlToLabel.set(url, label);
		} else {
			bodyLines.push(line);
		}
	}

	if (!urlToLabel.has(STANDARD_VERSION_URL)) {
		ensureUrlLabel("standard-version", STANDARD_VERSION_URL);
	}

	const firstHeading = bodyLines.findIndex((line) =>
		VERSION_HEADING.test(line),
	);
	if (firstHeading < 0) {
		throw new Error("no version heading found in changelog");
	}

	const body = bodyLines.slice(firstHeading);
	const starts = [];
	for (let i = 0; i < body.length; i += 1) {
		if (VERSION_HEADING.test(body[i])) starts.push(i);
	}

	const out = [...canonicalHeader];
	for (let i = 0; i < starts.length; i += 1) {
		const start = starts[i];
		const end = i + 1 < starts.length ? starts[i + 1] : body.length;
		const blockLines = body
			.slice(start, end)
			.map((line) => line.replace(/\s+$/, ""));
		while (blockLines.length && !blockLines[blockLines.length - 1].trim()) {
			blockLines.pop();
		}
		out.push("", ...normalizeBlock(blockLines));
	}

	if (definitionOrder.length) {
		out.push("");
		for (const label of definitionOrder) {
			out.push(`[${label}]: ${definitions.get(label)}`);
		}
	}

	fs.writeFileSync(file, `${out.join("\n")}\n`);
}

try {
	main();
} catch (error) {
	console.error(`changelog-normalize: ${error.message}`);
	process.exit(1);
}
