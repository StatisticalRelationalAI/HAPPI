FROM julia:latest

# Limit Julia to a single thread during build
# ENV JULIA_NUM_THREADS=1
# Force Pkg to download one artifact at a time
# ENV JULIA_PKG_CONCURRENT_DOWNLOADS=1

WORKDIR /app
ENV JULIA_PKG_SERVER=""
ENV JULIA_DEPOT_PATH="/julia_depot" 
RUN mkdir -p ${JULIA_DEPOT_PATH}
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

RUN chmod -R 777 ${JULIA_DEPOT_PATH}

# remove copied files
WORKDIR /
RUN rm -rf /app