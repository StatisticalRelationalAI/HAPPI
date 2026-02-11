FROM julia:latest

WORKDIR /app
# needed by Documenter
RUN cat /etc/resolv.conf
RUN ping 8.8.8.8
RUN host google.com

RUN apt-get update -qq && apt-get install -y git

COPY Project.toml /app/

RUN mkdir -p /app/test/
COPY ./test/Project.toml /app/test/

RUN mkdir -p /app/docs/
COPY ./docs/Project.toml /app/docs/

RUN julia --project=/app -e 'using Pkg; Pkg.instantiate(); Pkg.precompile()'
RUN julia --project=/test -e 'using Pkg; Pkg.instantiate(); Pkg.precompile()'
RUN julia --project=/docs -e 'using Pkg; Pkg.instantiate(); Pkg.precompile()'