# CleanStart Security Advisories

This repository holds CleanStart's security advisories for packages in the CleanStart
distribution. Each advisory is one machine-readable record in the
[OSV format](https://ossf.github.io/osv-schema/).

The records tell you which CleanStart package a vulnerability affects, which versions are
affected, and the CleanStart version that fixes it, when a fix has shipped.

## Record format

- Format: OSV. New and updated records declare `"schema_version": "1.9.2"`. Older records may
  declare an earlier OSV schema version.
- Ecosystem: `CleanStart`. Each affected package has `"ecosystem": "CleanStart"` and a package URL
  of the form `pkg:apk/cleanstart/<package>`.
- Upstream identifiers, such as CVE and GHSA IDs, are listed in the record's `upstream` field.
- Each record has an `ADVISORY` reference that links to its own file in this repository.
- A withdrawn record stays in the repository and has a `withdrawn` timestamp. It is not deleted.

## Layout

```
advisories/<year>/CLEANSTART-<year>-<id>.json
```

There is one file per advisory. The file name is the advisory ID with `.json` added. `<year>`
is the year in the ID, so every file is in the folder named for that year.

## Identifiers

CleanStart advisory IDs look like `CLEANSTART-YYYY-XXNNNNN`: the year, two capital letters,
then five digits (for example, `CLEANSTART-2026-AB12345`).

- An ID is the permanent key for one advisory. It always refers to the same vulnerability in the
  same CleanStart package, and it is never reused for anything else.
- Use the `upstream` field to link a CleanStart advisory to its CVE or GHSA.
- The year in an ID is only part of the name. It is not the disclosure date, the CVE year or the
  publication date. Use the `published` and `modified` fields for dates.

## Using the advisories

### OSV.dev and osv-scanner

OSV.dev imports these records under the `CleanStart` ecosystem. You can read a record from the
OSV.dev API:

```
curl -s https://api.osv.dev/v1/vulns/CLEANSTART-YYYY-XXNNNNN
curl -s https://api.osv.dev/v1/query -d '{"package":{"ecosystem":"CleanStart","name":"<package>"}}'
```

You can also download all CleanStart records as a single archive:
`https://osv-vulnerabilities.storage.googleapis.com/CleanStart/all.zip`.

[osv-scanner](https://google.github.io/osv-scanner/) checks packages against OSV.dev:

```
osv-scanner scan -r <directory>
```

For offline scanning, osv-scanner can download its databases first with
`--download-offline-databases` and then run with `--offline`.

### Grype and Trivy

As of the date of this README, the published OS support lists for Grype and Trivy do not include
CleanStart. Neither tool documents reading this repository directly.

## Reporting a vulnerability

Please report security issues privately to **security@cleanstart.com**. Do not open a public issue.
[SECURITY.md](SECURITY.md) explains what to include and what happens next.

## Licence

The advisory records in this repository are licensed under the Apache License, Version 2.0. See
[LICENSE](LICENSE).
