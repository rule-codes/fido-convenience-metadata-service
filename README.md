# fido-convenience-metadata-service

Use this package when a relying party shows which passkey provider or authenticator holds a credential: the FIDO Alliance's Convenience Metadata Service 1.0 payload, with each AAGUID's friendly names, icons and provider logos.

Class: standard.

## Install

- `.package(url: "https://github.com/rule-codes/fido-convenience-metadata-service", branch: "main")`
- `.product(name: "FIDO Convenience Metadata Service", package: "fido-convenience-metadata-service")`

## Products

- `FIDO Convenience Metadata Service` (library)

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### FIDO_Convenience_Metadata_Service

- `FIDO.Convenience` (enum)
- `FIDO.Convenience.Metadata` (enum)
- `FIDO.Convenience.Metadata.Service` (enum)
- `FIDO.Convenience.Metadata.Service.Appearance` (enum)
- `FIDO.Convenience.Metadata.Service.Details` (struct)
- `FIDO.Convenience.Metadata.Service.Details.Image` (struct)
- `FIDO.Convenience.Metadata.Service.Error` (enum)
- `FIDO.Convenience.Metadata.Service.Payload` (struct)
- `FIDO.Convenience.Metadata.Service.Serial` (struct)

## Laws

- The payload has a serial number `no`; a newer payload has the next number (section 3.1.3).
- Each AAGUID's details have friendly names by language tag, and `en-US` is required (sections 3.1.1, 3.1.2). A name asked in another language falls back to `en-US`.
- An icon is more specific than a provider logo and is shown when present (section 3.1.2).
- The all-zero AAGUID, which an authenticator gives when it does not say, names no provider.
- The payload is read here; downloading and caching the BLOB from c-mds.fidoalliance.org, at most once a day, is the product's job (section 3.2).
