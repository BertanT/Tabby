# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Added

### Changed

### Deprecated

### Removed

### Fixed

### Security

## [0.0.1] - 2026-11-30

**Please do keep in mind that I consider this an "alpha" version as I still have breaking API change and improvements
underway. Linux will also be fully supported in the upcoming release, as there are only tiny changes needed to get 
it working! Until then, I hope you enjoy what I have built so far, and please wish me luck with my finals!**

### Added
- This marks the first minimal version of Tabby that currently build and runs on macOS
- HTTP 1.1 server based on SwiftNIO with design inspirations from ExpressJS and Hummingbird
- Live route registration and deletion without server restart
- Middleware support
- Fully concurrent and built on structured concurrency
- Enum based access to common HTTP headers and a convenient security header setup function
- Friendly abstractions and initializers of requests/responses that carry plaintext, HTML, JSON (and other codeables)
- Cute 404 response
- Detailed DocC documentation and a quick start guide included in the box!
