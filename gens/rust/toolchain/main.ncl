let gens = import gens in
{ mise = gens.defaults { tools.rust = (import "../mise.toml").tools.rust } }
