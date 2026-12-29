# ietf-rfc-5652

An independent implementation of IETF RFC 5652. Not affiliated with, endorsed by or certified by the IETF.

RFC 5652: signed data of the Cryptographic Message Syntax.

Class: standard.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €2,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/ietf-rfc-5652", branch: "main")`
- `.product(name: "IETF RFC 5652", package: "ietf-rfc-5652")`

Module `Either` here has the same name as the one of pointfreeco/swift-prelude; to use both, write:

`.product(name: "Either", package: "swift-prelude", moduleAliases: ["Either": "PointFreeEither"])`

Module `Tagged` here has the same name as the one of pointfreeco/swift-tagged; to use both, write:

`.product(name: "Tagged", package: "swift-tagged", moduleAliases: ["Tagged": "PointFreeTagged"])`

## Products

- `IETF RFC 5652` (library)

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### IETF_RFC_5652

- `IETF.RFC.5652` (enum)
- `IETF.RFC.5652.Attributes` (struct)
- `IETF.RFC.5652.Attributes.Error` (enum)
- `IETF.RFC.5652.Attributes.Value` (protocol)
- `IETF.RFC.5652.CertificateChoices` (enum)
- `IETF.RFC.5652.ContentInfo` (enum)
- `IETF.RFC.5652.ContentType` (struct)
- `IETF.RFC.5652.EncapsulatedContentInfo` (struct)
- `IETF.RFC.5652.IssuerAndSerialNumber` (struct)
- `IETF.RFC.5652.MessageDigest` (struct)
- `IETF.RFC.5652.RevocationInfoChoice` (enum)
- `IETF.RFC.5652.SignedData` (struct)
- `IETF.RFC.5652.SignedData.Error` (enum)
- `IETF.RFC.5652.SignerIdentifier` (enum)
- `IETF.RFC.5652.SignerInfo` (struct)
- `IETF.RFC.5652.SignerInfo.Error` (enum)
- `IETF.RFC.5652.SigningTime` (struct)
- `IETF.RFC.5652.Version` (enum)
