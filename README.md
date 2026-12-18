# Synthetic Dart pub build-hook token lab

This private research repository contains synthetic packages and a synthetic
non-credential marker. It does not contain a GitHub token, secret, production
repository, or production data.

The workflow purposefully passes a literal marker named `GH_TOKEN` only to a
`dart run` step. The derived dependency's build hook records whether that
marker is visible in its own process or in an ancestor process, and a matched
job runs the same code without the marker.
