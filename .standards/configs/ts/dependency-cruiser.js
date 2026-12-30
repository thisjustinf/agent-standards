// dependency-cruiser configuration for agent-standards
//
// Consumers: copy this file as dependency-cruiser.config.js and adjust the
//            `from/to` path patterns to match your project's directory layout.
//            The rules below use generic patterns that work for most monorepos.
//
// Run: npx depcruise src --config dependency-cruiser.config.js --output-type dot
// Docs: https://github.com/sverweij/dependency-cruiser

module.exports = {
  // Core architecture rules
  forbid: [
    // No circular dependencies
    {
      name: 'no-circular',
      severity: 'error',
      from: { pathNot: '^node_modules' },
      to: { circular: true },
    },
    // Domain / feature layers must not import infrastructure
    {
      name: 'no-cross-layer-imports',
      severity: 'error',
      from: { path: '^src/(domains|features)/[^/]+$' },
      to: { path: '^src/(infrastructure|adapters|external)/' },
    },
    // No barrel re-exports that hide cycles
    {
      name: 'no-internal-modules',
      severity: 'error',
      from: { path: '^src/(domains|features)/[^/]+/index\\.ts$' },
      to: { path: '^src/(domains|features)/[^/]+/' },
    },
    // No relative imports crossing layer boundaries (domain → infrastructure)
    {
      name: 'no-domain-to-infrastructure',
      severity: 'error',
      from: { path: '^src/(domains|features)/' },
      to: { path: '^src/infrastructure/' },
      toName: '^',
    },
  ],

  // Allow lists (permitted imports)
  allow: [
    // type-only imports are OK (resolves via tsconfig paths)
    {
      name: 'type-only-imports',
      severity: 'warn',
      options: { tsPreCompilationDeps: true },
    },
    // Allow imports from node_modules
    {
      name: 'node-modules',
      severity: 'ignore',
      from: {},
      to: { path: '^node_modules/' },
    },
  ],

  // Options
  options: {
    // Resolve module paths from tsconfig.json paths alias
    tsConfig: {
      fileName: 'tsconfig.json',
    },
    // Only check files matching these patterns
    doNotResolve: ['node_modules/**'],
    // Exclude node_modules from all rules
    excludeRule: [
      {
        name: 'skip-node-modules',
        severity: 'ignore',
        from: { path: '^node_modules/' },
        to: {},
      },
    ],
    // Include symlinked packages
    includeOnly: ['src'],
    // Module system
    moduleSystem: 'Both',
  },

  // Reporter configuration
  reporter: {
    output: 'stylish',
    disableLog: false,
  },
}
