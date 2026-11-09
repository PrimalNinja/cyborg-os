' Version - CyborgOS's build number, from docs/build-info.txt's top entry (20261109-1).
' WRITTEN BY THE BUILDER (tools/cosbuild/src/cli.js, stampVersion) at every run / build: do not edit - add
' the build-info entry instead. Every hypervisor build (the four Hyp.cls) puts the two values in each
' bank's page zero - #0051 the date, #0053 the number - where VER reads them (CybSys.VersionDate /
' VersionNum): VER shows YYYYMMDD.NNN.
' (c) 2026 Cyborg Unicorn Pty Ltd - MIT License
Option Explicit
Public Const DATE = 13673        ' (year - 2000) * 512 + month * 32 + day: 2026-11-09
Public Const NUM = 1            ' the build's number that day (1-255)
