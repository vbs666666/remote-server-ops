# Security Policy

## Supported Content

This repository contains a Codex skill, shell helpers, and reference documentation. There is no hosted service or packaged release process.

## Reporting A Vulnerability

If you find a security issue in the skill logic, helper scripts, or documentation, please open a private report through GitHub Security Advisories if available. If private reporting is not enabled, contact the maintainer directly before opening a public issue.

When reporting, include:

- affected file paths
- a short description of the risk
- reproduction steps or a minimal example
- suggested mitigation, if known

## Scope Notes

- Do not commit credentials, private keys, tokens, or real server inventories
- Treat all SSH hostnames, usernames, and remote paths in documentation as examples unless explicitly configured by the user
- Destructive remote actions should remain opt-in and require clear user approval
