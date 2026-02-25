FROM julia:latest

# Environment variables
ENV JULIA_DEPOT_PATH="/julia_depot" 

# Install system dependencies
# (Added rm -rf to keep the image size small)
RUN apt-get update -qq && \
    apt-get install -y git

WORKDIR /app

# -------------------------------------------------------------
# STEP 1: Copy ONLY Project files to utilize Docker Layer Caching
# -------------------------------------------------------------
# If Manifest.toml exists, uncomment the lines below to ensure exact versions
COPY Project.toml ./
# COPY Manifest.toml ./ 

RUN mkdir -p test docs
COPY test/Project.toml ./test/
# COPY test/Manifest.toml ./test/
COPY docs/Project.toml ./docs/
# COPY docs/Manifest.toml ./docs/

# Create a dummy src file so Pkg.develop doesn't crash before we copy real source
RUN mkdir src && echo "module Dummy end" > src/Dummy.jl

# Download dependencies (This layer will be cached unless Project.toml changes)
RUN julia --project=/app -e 'using Pkg; Pkg.instantiate()' && \
    julia --project=/app/test -e 'using Pkg; Pkg.develop(PackageSpec(path = "/app/")); Pkg.instantiate()' && \
    julia --project=/app/docs -e 'using Pkg; Pkg.develop(PackageSpec(path = "/app/")); Pkg.instantiate()'

# -------------------------------------------------------------
# STEP 2: Copy the actual Source Code and Precompile
# -------------------------------------------------------------
COPY src/ ./src/

# Now precompile everything. 
RUN julia --project=/app -e 'using Pkg; Pkg.precompile()' && \
    julia --project=/app/test -e 'using Pkg; Pkg.precompile()' && \
    julia --project=/app/docs -e 'using Pkg; Pkg.precompile()'

# Make the depot writable by any user (useful for CI/CD environments)
# Note: chmod 777 creates a massive Docker layer. If you know the UID 
# running the container, it's better to use `chown -R <uid>:<gid>` instead.
RUN chmod -R 777 ${JULIA_DEPOT_PATH}

# DO NOT DELETE /app!
# If you delete /app, Julia will invalidate the precompilation cache.