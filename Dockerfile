FROM julia:latest

WORKDIR /app
# needed by Documenter
RUN apt-get update -qq && apt-get install -y git

COPY Project.toml /app/

RUN mkdir -p /app/src/
COPY src/Project.toml /app/src/

RUN mkdir -p /app/test/
COPY test/Project.toml /app/test/

RUN mkdir -p /app/docs/
COPY docs/Project.toml /app/docs/

RUN julia --project=/app -e 'using Pkg; Pkg.instantiate(); Pkg.precompile()'
RUN julia --project=/test -e 'using Pkg; Pkg.instantiate(); Pkg.precompile()'
RUN julia --project=/docs -e 'using Pkg; Pkg.instantiate(); Pkg.precompile()'