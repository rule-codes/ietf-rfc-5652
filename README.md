# ietf-rfc-5652

Use this package when you need to read, check or make a signed message of the Cryptographic Message Syntax, as RFC 5652 defines it: ContentInfo and SignedData in BER and DER. It takes no cryptography: you give the functions for digest and signature. A checked signer is not yet a trusted one: whether to trust its certificate stays with you, through Path.validate of ietf-rfc-5280.

Class: standard.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €1,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/ietf-rfc-5652", branch: "main")`
- `.product(name: "IETF RFC 5652", package: "ietf-rfc-5652")`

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
