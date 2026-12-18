# You can see sha256 hash in the following page:
# - https://hub.docker.com/_/eclipse-temurin/tags
FROM eclipse-temurin:21.0.13.1_2-jdk-resolute@sha256:bafa85c7fec16609937ed516e7d9218ff5b9a1f09eb8d61fb58be9ecbcf37b67

RUN export DEBIAN_FRONTEND=noninteractive \
 && apt-get update \
 && apt-get upgrade -y --no-install-recommends \
 && apt-get autoremove -y \
 && rm -rf /var/lib/apt/lists/*

# The release workflow sets these values automatically.
# - IMAGE_NAME: Image name (e.g., jdk21)
# - IMAGE_VERSION: JDK version (e.g., 21.0.13_9)
# - IMAGE_RELEASE: Build time in UTC (e.g., 202611120130)
ARG IMAGE_NAME=jdk21
ARG IMAGE_VERSION
ARG IMAGE_RELEASE

LABEL name="${IMAGE_NAME}" \
      maintainer="Scalar, Inc." \
      vendor="Scalar, Inc." \
      version="${IMAGE_VERSION}" \
      release="${IMAGE_RELEASE}" \
      summary="Temurin based JDK 21 for Scalar products" \
      description="Temurin based JDK 21 for Scalar products"
