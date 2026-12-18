#!/usr/bin/env bash

# Prints the Java version (the version of the JRE or the JDK) of a JRE image or
# a JDK image, which is used as the first part of the image tag
# `<Java version>.<build time>` (e.g., 21.0.13_9.202611120130).
#
# Usage: get_java_version.sh CONTEXT
#
# CONTEXT is the directory that includes the Dockerfile, and its name must be
# the Java major version (e.g., jre/21, jre-ubi/21, or jdk/25).
#
# The release workflow (.github/workflows/java-release-reusable.yaml) uses this
# script to decide the image tag. The CI
# (.github/workflows/java-ci-reusable.yaml and java-ci.yaml) also runs it in
# pull requests so that a Dockerfile from which the version cannot be taken is
# found before the merge.

set -e -o pipefail; [[ -n "$DEBUG" ]] && set -x

CONTEXT=${1%/}
if [[ -z "$CONTEXT" ]]; then
  echo "Usage: $0 CONTEXT" >&2
  exit 1
fi

DOCKERFILE="${CONTEXT}/Dockerfile"
if [[ ! -f "$DOCKERFILE" ]]; then
  echo "${DOCKERFILE} does not exist" >&2
  exit 1
fi

# Temurin based image: Use the tag of the base image.
#   FROM eclipse-temurin:21.0.13_9-jre-resolute@sha256:... -> 21.0.13_9
#   FROM eclipse-temurin:25.0.5_8-jdk-resolute@sha256:...  -> 25.0.5_8
java_version=$(sed -nE 's/^FROM[[:space:]]+eclipse-temurin:([0-9]+(\.[0-9]+)*_[0-9]+)-[^[:space:]]*.*$/\1/p' "$DOCKERFILE")

# UBI based image: Use the version of the OpenJDK RPM package.
# The RPM version is `<feature>.<interim>.<update>.<patch>.<build>`.
# The package name can include `-headless` and the epoch (`1:`).
#   java-21-openjdk-21.0.13.0.9-1.2.el10            -> 21.0.13_9
#   java-21-openjdk-headless-1:21.0.13.0.9-1.2.el10 -> 21.0.13_9
#   java-21-openjdk-21.0.13.1.9-1.2.el10            -> 21.0.13.1_9
if [[ -z "$java_version" ]]; then
  java_version=$(sed -nE 's/^.*[[:space:]]java-[0-9]+-openjdk(-headless)?-([0-9]+:)?([0-9]+\.[0-9]+\.[0-9]+)\.([0-9]+)\.([0-9]+)-[^[:space:]]+.*$/\3 \4 \5/p' "$DOCKERFILE" \
    | awk '{ if ($2 == "0") { print $1 "_" $3 } else { print $1 "." $2 "_" $3 } }')
fi

# This also fails if more than one version is found.
if [[ ! "$java_version" =~ ^[0-9]+(\.[0-9]+)*_[0-9]+$ ]]; then
  echo "Failed to get the Java version from ${DOCKERFILE}: '${java_version}'" >&2
  exit 1
fi

# The directory name is the Java major version. Fail if the Java in the
# Dockerfile is a different major version, because the image would be pushed
# with a tag of the wrong major version.
expected_major=$(basename "$CONTEXT")
actual_major="${java_version%%[._]*}"
if [[ "$actual_major" != "$expected_major" ]]; then
  echo "The Java version '${java_version}' in ${DOCKERFILE} does not match the directory name '${expected_major}'" >&2
  exit 1
fi

echo "$java_version"
