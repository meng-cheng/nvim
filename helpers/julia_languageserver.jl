using LanguageServer, SymbolServer

# Resolve a project dir (directory containing Project.toml) or fall back to pwd()
project_path = let p = Base.current_project(pwd())
    p === nothing ? pwd() : dirname(p)
end
depot_path = get(ENV, "JULIA_DEPOT_PATH", "")

@info "Running LanguageServer.jl" VERSION pwd() project_path depot_path
server = LanguageServer.LanguageServerInstance(stdin, stdout, project_path, depot_path)
server.runlinter = true
run(server)
