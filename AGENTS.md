# Shimmer-MATLAB-ID

The Shimmer MATLAB Instrumentation Driver. **This repo spans two product families**, which is the
first thing to get straight:

| Location | Family | What it is |
|---|---|---|
| repo root | **Shimmer3 / 3R** | `ShimmerDeviceHandler.m`, `ComPortEventData.m`, the `*example.m` scripts, `Legacy/`, `quaternion/` |
| `VerisenseTools/` | **Verisense** | Verisense MATLAB examples, a file parser and a configure/sync console app |

## It is a wrapper, not an implementation

The root drives the Shimmer wire format through Java, not through MATLAB code.
`ShimmerDeviceHandler.m` puts two prebuilt jars on the Java class path:

- **`libs/ShimmerJavaClass.jar`** is a build of the Shimmer Java API
  (`com.shimmerresearch.tools.matlab.ShimmerJavaClass`, from `Shimmer-Java-Android-API`). It does
  the connecting, parsing and calibration.
- **`ShimmerBiophysicalProcessingLibrary_Rev_0_10.jar`** is **closed source**. It provides
  `PPGtoHRAlgorithm`, `ECGtoHRAdaptive`, and the deprecated `ECGtoHRAlgorithm`. Prefer
  `ECGtoHRAdaptive`, which is both more accurate and more efficient.

A parsing, protocol or calibration fix belongs in the Java API upstream. Do not reimplement
wire-format logic in MATLAB. The fix reaches here only when the jar is updated:

- The Java API's release workflow opens an `Update ShimmerJavaClass.jar to Shimmer Java API
  <version>` pull request here.
- Merging it publishes a release of the MATLAB API: `.github/workflows/release.yml` tags the next
  patch after the latest `vX.Y.Z`, and names the Java API version in the title.

Don't hand-edit or hand-replace `libs/ShimmerJavaClass.jar` outside that flow.

## `VerisenseTools/FileParser` is a vendored build, and it has drifted

`VerisenseFileParserPC.jar` plus `VerisenseFileParserPC_lib/` and a bundled JRE 1.8 is a **build of
`ASM_PC/VerisenseFileParser`**, not a second implementation. Nothing links the two.

It is stale: the changelog here stops at **2023-02-10** (parser 1.02.039) while
`ASM_PC/VerisenseFileParser` was last changed **2026-08-14**. Treat parsed output from this jar as
potentially behind the current parser, and re-vendor rather than patch the jar in place.

The Verisense MATLAB examples are **Pre-Alpha**. `VerisenseTools/datarecordingexample.m` is the
intended starting point.

## Older MATLAB versions need a Java class path override

The driver requires specific Apache Commons Math versions — `libs/commons-math-2.2.jar` and
`libs/commons-math3-3.6.jar`. MATLAB 2012 and 2014 bundle older ones and will load theirs instead,
so a `javaclasspath.txt` in the script's directory must point at the bundled jars. `Readmejavaclasspath.txt`
has the detail. A failure here looks like a maths or algorithm bug rather than a class path problem,
which is what makes it worth knowing.

## Testing

There is no automated test and no CI build: the only workflow is `release.yml`. Running an example
needs MATLAB and a Shimmer or Verisense device. Say in the pull request what you ran it on, or that
you couldn't.
