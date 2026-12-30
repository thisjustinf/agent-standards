# Boundary configuration for agent-standards Elixir projects
#
# Consumers: copy this file into your project's config/ directory and update
#             the module prefixes and boundary definitions to match your app.
#
# Docs: https://hexdocs.pm/boundary/Boundary.html
#       https://github.com/whatyouexpect/boundary

defmodule AgentStandards.Boundary do
  use Boundary

  # ---------------------------------------------------------------------------
  # Boundary definitions
  # ---------------------------------------------------------------------------

  boundary :domain do
    # Modules that belong to the domain boundary
    packages []
    # External deps the domain is allowed to call (library package names)
    deps [:ecto, :logger]
    # Internal modules the domain can depend on (must be empty or minimal)
    imports [AgentStandards.Domain.*]
  end

  boundary :application do
    packages []
    deps [:domain, :phoenix, :logger]
    imports [AgentStandants.Domain.*, AgentStandants.Application.*]
  end

  boundary :infrastructure do
    packages []
    deps [:application, :ecto, :phoenix]
    imports [
      AgentStandants.Domain.*,
      AgentStandants.Application.*,
      AgentStandants.Infrastructure.*
    ]
  end

  # ---------------------------------------------------------------------------
  # Global defaults
  # ---------------------------------------------------------------------------

  # Enforce call-checking at compile time (catches boundary violations early)
  use_boundary.check_calls?

  # Allow imports from the standard library without explicit import declaration
  use_boundary.allow [:kernel, :stdlib]
end
