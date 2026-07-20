FROM julia:latest

# Environment variables
# ENV JULIA_DEPOT_PATH="/julia_depot"
# RUN addgroup --gid 1000 user \
#	&& adduser user --uid 1000 --ingroup user --gecos "" --home /home/user/ --disabled-password
# USER user

# Install system dependencies
# (Added rm -rf to keep the image size small)
RUN apt-get update -qq && \
    apt-get install -y git

WORKDIR /builds/jan.speller/HACP_EACP_Julia

# Precompile
COPY Project.toml /builds/jan.speller/HACP_EACP_Julia
COPY test/runtests.jl /builds/jan.speller/HACP_EACP_Julia/test/
COPY docs/Project.toml /builds/jan.speller/HACP_EACP_Julia/docs/
RUN mkdir /builds/jan.speller/HACP_EACP_Julia/src
RUN echo "module hACP end" > /builds/jan.speller/HACP_EACP_Julia/src/hACP.jl

RUN julia --project=/builds/jan.speller/HACP_EACP_Julia -e 'using Pkg; Pkg.instantiate(); Pkg.precompile()'
RUN julia --project=/builds/jan.speller/HACP_EACP_Julia/docs -e 'using Pkg; Pkg.instantiate(); Pkg.precompile()'
RUN julia --project=/builds/jan.speller/HACP_EACP_Julia -e 'using Pkg; Pkg.test();'
# RUN julia --project=/builds/jan.speller/HACP_EACP_Julia -e 'using TestReports; TestReports.test("hACP"; coverage = true)'

CMD ["/bin/bash"]