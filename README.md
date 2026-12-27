# fido-convenience-metadata-service

An independent implementation of FIDO Convenience Metadata Service. Not affiliated with, endorsed by or certified by the FIDO Alliance.

FIDO Convenience Metadata Service 1.0: passkey provider names and icons by AAGUID.

Class: standard.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €1,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/fido-convenience-metadata-service", branch: "main")`
- `.product(name: "FIDO Convenience Metadata Service", package: "fido-convenience-metadata-service")`

Module `Either` here has the same name as the one of pointfreeco/swift-prelude; to use both, write:

`.product(name: "Either", package: "swift-prelude", moduleAliases: ["Either": "PointFreeEither"])`

Module `Lazy` here has the same name as the one of guillermomuntaner/Burritos; to use both, write:

`.product(name: "Burritos", package: "Burritos", moduleAliases: ["Lazy": "BurritosLazy"])`

Module `Storage` here has the same name as the one of supabase/supabase-swift; to use both, write:

`.product(name: "Storage", package: "supabase-swift", moduleAliases: ["Storage": "SupabaseStorage"])`

Module `Tagged` here has the same name as the one of pointfreeco/swift-tagged; to use both, write:

`.product(name: "Tagged", package: "swift-tagged", moduleAliases: ["Tagged": "PointFreeTagged"])`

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

- `FIDO.ConvenienceMetadataService` (enum)
- `FIDO.ConvenienceMetadataService.Appearance` (enum)
- `FIDO.ConvenienceMetadataService.Details` (struct)
- `FIDO.ConvenienceMetadataService.Details.Image` (struct)
- `FIDO.ConvenienceMetadataService.Error` (enum)
- `FIDO.ConvenienceMetadataService.Payload` (struct)
- `FIDO.ConvenienceMetadataService.Serial` (struct)
