import Lake
open Lake DSL System

package "LeanPNG" where
  version := v!"0.1.0"
  testDriver := "LeanPNGTest"

target ffiLib (pkg : NPackage __name__) : FilePath := do
  let oFile := pkg.buildDir / "ffi" / "FFI.o"
  let aFile := pkg.buildDir / "ffi" / "libLeanPngFFI.a"
  let srcFile ← inputFile (pkg.dir / "LeanPNG" / "FFI.c") false
  let lean ← getLeanInstall
  let oJob ← buildO oFile srcFile
    (weakArgs := #[s!"-I{lean.includeDir}", "-I/opt/local/include/libpng16", "-I/opt/local/include"])
    (compiler := "cc")
  buildStaticLib aFile #[oJob]

def linkObjs : TargetArray FilePath := #[ffiLib]
def linkArgs : Array String := #["-L/opt/local/lib", "-lpng16"]

lean_lib LeanPNG where
  moreLinkObjs := linkObjs
  moreLinkArgs := linkArgs

@[default_target]
lean_exe "LeanPNGTest" where
  root := `Test
  moreLinkObjs := linkObjs
  moreLinkArgs := linkArgs
