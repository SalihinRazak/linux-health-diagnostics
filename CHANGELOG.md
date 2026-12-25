# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Added
- CI workflow with GitHub Actions (syntax check, executable check, ShellCheck)
- CI status badge in README
- Input validation for `--threshold-disk` and `--threshold-mem`
- Error reporting in `collect-diag.sh` (records failed commands)
- `umask 077` to protect generated diagnostic archives

## [1.0.0] - 2026-12-24

### Added
- Initial release: `health-check.sh` and `collect-diag.sh`
- Sample output in `sample-output/`
- README documentation
