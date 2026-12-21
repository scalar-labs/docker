# You can see sha256 hash in the following page:
# - https://catalog.redhat.com/en/software/containers/ubi10/ubi-minimal/66f1504a379b9c2cf23e145c
FROM registry.access.redhat.com/ubi10/ubi-minimal:1796911441@sha256:029db6a61c7389158b92b24fd06664a8e3915bdf347bfcaf5603da12aad503e0

RUN microdnf update -y \
 && microdnf install java-21-openjdk-headless-1:21.0.13.1.2-1.2.el10 shadow-utils-4.15.0-13.el10_3.1 --setopt=install_weak_deps=0 --nodocs -y \
 && microdnf clean all \
 && rm -rf /var/cache/yum

# The release workflow sets these values automatically.
# - IMAGE_NAME: Image name (e.g., jre21-ubi)
# - IMAGE_VERSION: JRE version (e.g., 21.0.13_9)
# - IMAGE_RELEASE: Build time in UTC (e.g., 202611120130)
ARG IMAGE_NAME=jre21-ubi
ARG IMAGE_VERSION
ARG IMAGE_RELEASE

LABEL name="${IMAGE_NAME}" \
      maintainer="Scalar, Inc." \
      vendor="Scalar, Inc." \
      version="${IMAGE_VERSION}" \
      release="${IMAGE_RELEASE}" \
      summary="UBI based JRE 21 for Scalar products" \
      description="UBI based JRE 21 for Scalar products"
