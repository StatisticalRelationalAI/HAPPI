FROM julia:latest

WORKDIR /app
ENV JULIA_PKG_SERVER=""
RUN julia -e 'using Pkg; Pkg.Registry.add("General")'
# needed by Documenter
RUN apt-get update -qq && apt-get install -y git

COPY Project.toml /app/
RUN mkdir -p /app/src/
COPY src/ /app/src/


RUN mkdir -p /app/test/
COPY ./test/Project.toml /app/test/
RUN julia --project=/app/test -e 'using Pkg; Pkg.develop(PackageSpec(path = "/app/"))'

RUN mkdir -p /app/docs/
COPY ./docs/Project.toml /app/docs/
RUN julia --project=/app/docs -e 'using Pkg; Pkg.develop(PackageSpec(path = "/app/"))'

RUN julia --project=/app -e 'using Pkg; Pkg.instantiate(); Pkg.precompile()'
RUN julia --project=/app/test -e 'using Pkg; Pkg.instantiate(); Pkg.precompile()'
RUN julia --project=/app/docs -e 'using Pkg; Pkg.instantiate(); Pkg.precompile()'

# remove copied files
RUN rm -rf /app/src