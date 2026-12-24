# Boundary configuration for Elixir - agent-standards

# Module dependency boundaries

defmodule AgentStandards.Boundary do
  use Boundary

# Define boundaries

  boundary :domain do
    deps [ecto,logger]
  end

  boundary :application do
    deps [domain,phoenix]
  end

  boundary :infrastructure do
    deps [application,ecto]
  end

# Cross-boundary restrictions

  :check_calls? true
end
