# Changelog

## 2026-11-29
Update file parser version from 1.02.039 to v2.01.000\
Built from the same source as the cloud file parser (c7196a7b), with the Shimmer Java API built
from source at fb49f691.

**Java 11 or later is now required**\
The parser no longer runs on Java 8. The bundled runtime is now `jre-11.0.25`, a 64-bit Eclipse
Temurin 11.0.25+9 image made with `jlink` (the Java SE modules plus `jdk.localedata`,
`jdk.charsets`, `jdk.crypto.ec`, `jdk.zipfs` and `jdk.unsupported`). It replaces the 32-bit
`jre1.8.0_141`. Point `JAVA_HOME` and `PATH` at `jre-11.0.25`, or run
`jre-11.0.25\bin\java -jar VerisenseFileParserPC.jar <path>`.

**Output**\
Gen-1 Verisense IMU accelerometer files parse to the same CSVs as before, file for file and byte
for byte, apart from the parser version in each CSV header (`Parser: Version = v2.01.000`).

**New**
- Second-generation Verisense (SR68-9) LSM6DSV accelerometer, gyroscope and magnetometer, VD6283
  ambient light and MLX90632 skin temperature CSVs (DEV-793, DEV-922, DEV-958)
- Non-wear detection on LSM6DSV data (DEV-875)
- The slow-sensor sample rate is taken from the payload header (DEV-974)

**Bug**
- **ASM-2344** A folder in the path whose name starts with `69` or `70` no longer hides files
  from the non-wear check. Only file names that start with `69` or `70` (RTC not set) are left out.
- **ASM-2372** A firmware internal version whose low byte is 0x80 or above is read correctly
- CSVs are written as UTF-8 on every platform (DEV-793). Their content is ASCII, so the bytes
  don't change.

**Library folder**\
`VerisenseFileParserPC_lib` holds only the libraries the parser can reach: 29 jars, 24 MB, out of
the 121 on the cloud parser's runtime classpath. Left out are the Shimmer Java API's gRPC, Netty,
OpenTelemetry, JNA and BouncyCastle PKIX stacks, and the AWS SDK modules used only by the cloud
parser.
