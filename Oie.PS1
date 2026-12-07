#;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;POWERSHELL.EXE
# POWERSHELL.EXE
# 8 VARIABLES {0}-{7} ALL USED IN EVERY SENTENCE
# TARGET = 3453.4837 UNIQUE SENTENCES
# FOR LOOPS ONLY (NO WHILE)
# EULER NUMBER e + HANGUL MAPPING (496 ARRAY BASIS)
# E CONSTANT ALGORITHM: e = SUM(1/n!), n=0..18 (19 terms)
$ErrorActionPreference = "Stop"

# ============================================================
# 0. ENCODING (UNICODE ONLY)
# ============================================================
try {
    [Console]::OutputEncoding = New-Object System.Text.UnicodeEncoding -ArgumentList @($false, $false)
    $OutputEncoding = New-Object System.Text.UnicodeEncoding -ArgumentList @($false, $false)
} catch {}

$UNICODE = New-Object System.Text.UnicodeEncoding -ArgumentList @($false, $true)

# ============================================================
# 0.5 EULER NUMBER e (SERIES ALGORITHM) + HANGUL MAPPING
# ============================================================
# e = SUM(1 / n!) ; 19 terms (n=0..18) give double-precision accuracy for this use.
$Base496 = 496
$EulerE = 1.0
$EulerTerm = 1.0
for ($eN = 1; $eN -le 18; $eN++) {
    $EulerTerm = $EulerTerm / $eN
    $EulerE = $EulerE + $EulerTerm
}
$EulerScaled = [int64][Math]::Round($EulerE * 1000000000.0)
$PiValue = [Math]::PI
$SqrtResult = [int][Math]::Sqrt($Base496)
$EulerResult = [int][Math]::Round($EulerE * $Base496)
$HangulEuler = [char](44032 + ($EulerResult % 11172))
$HangulSqrt  = [char](44032 + ($SqrtResult % 11172))
$EulerSeed = [int]($EulerScaled % 2147483647)

# ============================================================
# 0.6 E-CONSTANT SEED DERIVATION
# ============================================================
$CalcA = $EulerE
$CalcB = $EulerScaled
$CalcC = $EulerE * $Base496
$CalcD = $CalcC + $SqrtResult
$CalcResult = $EulerE
$CalcSeed = [int](($EulerScaled + $Base496 + $SqrtResult) % 2147483647)
$HangulCalc = [char](44032 + ($CalcSeed % 11172))
$Target = 5369
$CombinedSeed = [int](($EulerSeed + $CalcSeed + $Target) % 2147483647)
# ============================================================
# 1. REPORT BUFFER
# ============================================================
$report = New-Object 'System.Collections.Generic.List[string]'

function Add-Report {
    param([string]$Message)
    if ($null -ne $script:report) { [void]$script:report.Add($Message) }
}

function Write-Clear {
    param(
        [Parameter(Mandatory = $false)][string]$Message,
        [ConsoleColor]$Color = [ConsoleColor]::Green,
        [ConsoleColor]$BackgroundColor = [ConsoleColor]::Black
    )
    try { Write-Host $Message -ForegroundColor $Color -BackgroundColor $BackgroundColor }
    catch { Write-Host $Message }
    Add-Report $Message
}

function Show-Section {
    param([string]$Title)
    Write-Host ""
    Write-Host ("========== {0} ==========" -f $Title) -ForegroundColor Cyan
    Add-Report ("========== {0} ==========" -f $Title)
}

# ============================================================
# 1.5 DISPLAY E CONSTANT + CALCULATION
# ============================================================
Show-Section "E CONSTANT SERIES + HANGUL MAPPING"
Write-Clear "BASE            : $Base496" -Color White
Write-Clear "E CONSTANT e    : $EulerE" -Color White
Write-Clear "π (Pi)          : $PiValue" -Color White
Write-Clear "E SERIES TERMS  : 19" -Color White
Write-Clear "EULER RESULT    : $EulerResult" -Color White
Write-Clear "SQRT RESULT     : $SqrtResult" -Color White
Write-Clear ("HANGUL EULER    : {0} (U+{1:X4})" -f $HangulEuler, [int][char]$HangulEuler) -Color Yellow
Write-Clear ("HANGUL SQRT     : {0} (U+{1:X4})" -f $HangulSqrt, [int][char]$HangulSqrt) -Color Yellow
Write-Clear "EULER SEED      : $EulerSeed" -Color White

Show-Section "E-CONSTANT SEED DERIVATION"
Write-Clear ("STEP A (e)      : {0}" -f $CalcA) -Color White
Write-Clear ("STEP B (e*1e9)  : {0}" -f $CalcB) -Color White
Write-Clear ("STEP C (e*496)  : {0}" -f $CalcC) -Color White
Write-Clear ("STEP D (+sqrt)  : {0}" -f $CalcD) -Color White
Write-Clear ("E VALUE         : {0}" -f $CalcResult) -Color White
Write-Clear ("CALC SEED       : {0}" -f $CalcSeed) -Color White
Write-Clear ("HANGUL CALC     : {0} (U+{1:X4})" -f $HangulCalc, [int][char]$HangulCalc) -Color Yellow
Write-Clear ("COMBINED SEED   : {0}" -f $CombinedSeed) -Color Cyan

# ============================================================
# 2. PATHS
# ============================================================
$BasePath = "K:\IU0728\0728\wsl-A\text_raw"

$TextFiles = @(
    [PSCustomObject]@{Code="006";Name="NOVEL";Path=(Join-Path $BasePath "006.TXT")}
    [PSCustomObject]@{Code="007";Name="ESSAY";Path=(Join-Path $BasePath "007.TXT")}
    [PSCustomObject]@{Code="008";Name="REVIEW";Path=(Join-Path $BasePath "008.TXT")}
    [PSCustomObject]@{Code="009";Name="POEM";Path=(Join-Path $BasePath "009.TXT")}
)

$IUFile         = Join-Path $BasePath "OAA0001_IU.txt"
$TransportFile  = Join-Path $BasePath "OAB0002_TRANSPORT.txt"
$MovementFile   = Join-Path $BasePath "OAC0003_MOVEMENT.txt"
$AtmosphereFile = Join-Path $BasePath "OAE0005_ATMOSPHERE.txt"

$TemplateFile     = Join-Path $BasePath "OAD0004_TEMPLATES.txt"
$BaseTemplateFile = Join-Path $BasePath "OAD0004_TEMPLATES_BASE.txt"

$PersonPatternFile     = Join-Path $BasePath "OAF0006_PERSON_PATTERNS.txt"
$TransportPatternFile  = Join-Path $BasePath "OAG0007_TRANSPORT_PATTERNS.txt"
$MovementPatternFile   = Join-Path $BasePath "OAH0008_MOVEMENT_PATTERNS.txt"
$AtmospherePatternFile = Join-Path $BasePath "OAI0009_ATMOSPHERE_PATTERNS.txt"

$ParticleFile = Join-Path $BasePath "O09.TXT"

$FallbackIUFile         = Join-Path $BasePath "OBA0010_FALLBACK_IU.txt"
$FallbackTransportFile  = Join-Path $BasePath "OBB0011_FALLBACK_TRANSPORT.txt"
$FallbackMovementFile   = Join-Path $BasePath "OBC0012_FALLBACK_MOVEMENT.txt"
$FallbackAtmosphereFile = Join-Path $BasePath "OBD0013_FALLBACK_ATMOSPHERE.txt"

$DefaultPersonFile     = Join-Path $BasePath "OBE0014_DEFAULT_PERSON.txt"
$DefaultTransportFile  = Join-Path $BasePath "OBF0015_DEFAULT_TRANSPORT.txt"
$DefaultMovementFile   = Join-Path $BasePath "OBG0016_DEFAULT_MOVEMENT.txt"
$DefaultAtmosphereFile = Join-Path $BasePath "OBH0017_DEFAULT_ATMOSPHERE.txt"

$CandidateFile = Join-Path $BasePath "EXTRACTED_CANDIDATES.txt"
$OutputPath = Join-Path $BasePath "OUT"
$PunctuationPath = Join-Path $OutputPath "PUNCTUATION"
$BackupPath = Join-Path $OutputPath "TEMPLATE_BACKUPS"
$null = New-Item -ItemType Directory -Path $OutputPath,$PunctuationPath,$BackupPath -Force

$script:Random = New-Object System.Random($CombinedSeed)

# ============================================================
# 3. FILE HELPERS (UNICODE ONLY)
# ============================================================
function Write-Lines([string]$Path,[string[]]$Lines) {
    [System.IO.File]::WriteAllLines($Path,$Lines,$UNICODE)
}
function Read-Lines([string]$Path) {
    if (!(Test-Path -LiteralPath $Path -PathType Leaf)) { return @() }
    $a=@([System.IO.File]::ReadAllLines($Path,$UNICODE) | ForEach-Object {$_.Trim()} | Where-Object {$_ -and -not $_.StartsWith("#")} | Select-Object -Unique)
    return $a
}
function Read-Words([string]$Path) {
    if (!(Test-Path -LiteralPath $Path -PathType Leaf)) { return @() }
    $raw=[System.IO.File]::ReadAllText($Path,$UNICODE)
    $a=@($raw -split '[,;]|\r\n|\n|\r' | ForEach-Object {$_.Trim()} | Where-Object {$_ -and -not $_.StartsWith("#")} | Select-Object -Unique)
    return $a
}
function Read-Patterns([string]$Path) {
    if (!(Test-Path -LiteralPath $Path -PathType Leaf)) {return @()}
    $a=@([System.IO.File]::ReadAllLines($Path,$UNICODE) | ForEach-Object {$_.Trim()} | Where-Object {$_ -and -not $_.StartsWith("#")} | Select-Object -Unique)
    return $a
}
function Ensure-File([string]$Path, [string[]]$DefaultLines) {
    if (!(Test-Path -LiteralPath $Path -PathType Leaf)) {
        Write-Lines $Path $DefaultLines
        Write-Host "CREATED (UNICODE): $Path" -ForegroundColor Yellow
    }
}

# ============================================================
# 4. HARDCODED FALLBACKS
# ============================================================
$HardFallbackIU = @('아이유','그녀','그','남자','여자','소년','소녀','형사','수사관','인물','엄마','아빠','아내','남편','친구','동료','선배','후배','아이','어른','청년','노인','학생','선생','의사','경찰','기자','작가','화가','음악가')
$HardFallbackTransport = @('지하철역','지하철','전철','열차','기차','버스','택시','승강장','정류장','기차역','철도','선로','오류동역','인천역','서울역','도로','고속도로','육교','터널','골목길','광장','공원','시장','학교','병원','도서관','카페','식당','극장','운동장')
$HardFallbackMovement = @('걸어갔다','다가갔다','돌아갔다','지나갔다','이동했다','출발했다','도착했다','향했다','멈추었다','돌아섰다','열었다','닫았다','바라보았다','살펴보았다','확인했다','기다렸다','떠났다','떠올렸다','뛰어갔다','서둘렀다','들어갔다','나왔다','앉았다','일어났다','뛰었다','걸었다','달렸다','숨었다','나타났다','사라졌다')
$HardFallbackAtmosphere = @('어두운','밝은','고요한','조용한','차가운','따뜻한','쓸쓸한','외로운','불안한','긴장된','낯선','희미한','평온한','무거운','차분한','어둡게','밝게','조용히','천천히','급하게','조심스럽게','희미하게','화창한','흐린','맑은','습한','건조한','시원한','더운','추운')

$HardDefaultPerson = @('아이유는','아이유가','아이유를','아이유의','그녀는','그녀가','그녀를','그녀의','그는','그가','그를','그의','남자는','남자가','남자를','남자의','여자는','여자가','여자를','여자의','소년은','소년이','소년을','소녀는','소녀가','소녀를','형사는','형사가','형사를','수사관은','수사관이','수사관을')
$HardDefaultTransport = @('지하철역','지하철','전철','열차','기차','버스','택시','승강장','정류장','기차역','철도','선로','오류동역','인천역','서울역','도로','고속도로','육교','터널','골목길')
$HardDefaultMovement = @('걸어갔다','걸어갔','걸어가','다가갔다','다가갔','다가가','돌아갔다','돌아갔','돌아가','지나갔다','지나갔','지나가','이동했다','이동하였','이동하','출발했다','출발하였','출발하','도착했다','도착하였','도착하','향했다','향하였','향하','멈추었다','멈췄다','멈추','돌아섰다','돌아서','열었다','닫았다','바라보았다','살펴보았다','확인했다','기다렸다','떠났다','떠올렸다')
$HardDefaultAtmosphere = @('어두운','밝은','고요한','조용한','차가운','따뜻한','쓸쓸한','외로운','불안한','긴장된','낯선','희미한','평온한','무거운','차분한','어둡게','밝게','조용히','천천히','급하게','조심스럽게','희미하게')

# ============================================================
# 5. AUTO-CREATE EXTERNAL FILES
# ============================================================
Show-Section "AUTO-CREATE EXTERNAL FILES"

Ensure-File $FallbackIUFile $HardFallbackIU
Ensure-File $FallbackTransportFile $HardFallbackTransport
Ensure-File $FallbackMovementFile $HardFallbackMovement
Ensure-File $FallbackAtmosphereFile $HardFallbackAtmosphere

Ensure-File $DefaultPersonFile $HardDefaultPerson
Ensure-File $DefaultTransportFile $HardDefaultTransport
Ensure-File $DefaultMovementFile $HardDefaultMovement
Ensure-File $DefaultAtmosphereFile $HardDefaultAtmosphere

# ============================================================
# 6. AUTO-CREATE PARTICLE FILE (O09.TXT)
# ============================================================
Show-Section "AUTO-CREATE PARTICLE FILE (O09.TXT)"

$ParticleDefaults = @{
    PERSON=@('는','은','가','이','께서','를','을','의','에게','한테','께','이라는','라는','이라고','라고','이란','란','이며','며','이고','고')
    TRANSPORT=@('역','장','거리','로','길','교','터널','선','선로','철도','정류장','승강장','실','서','방','문','상','원')
    MOVEMENT=@('갔다','왔다','났다','섰다','았다','었다','였다','이었다','했다','하였다','보았다','주었다','냈다','쳤다','던졌다','잡았다','놓았다','열었다','닫았다','피웠다','껐다','웃었다','울었다','지었다','봤다','줬다','갔','왔','났','섰')
    ATMOSPHERE=@('운','은','한','된','는','던','게','히','스러운','스럽게','며','해','로운','답게','스레','롭게')
}

if (!(Test-Path -LiteralPath $ParticleFile -PathType Leaf)) {
    $p=New-Object 'System.Collections.Generic.List[string]'
    $p.Add("# O09.TXT - PARTICLE / SUFFIX PATTERNS")
    $p.Add("# ONE ITEM PER LINE")
    $p.Add("# SECTIONS: PERSON, TRANSPORT, MOVEMENT, ATMOSPHERE")
    $p.Add("")
    foreach($key in @('PERSON','TRANSPORT','MOVEMENT','ATMOSPHERE')) {
        $p.Add("[$key]")
        foreach($v in $ParticleDefaults[$key]) {$p.Add($v)}
        $p.Add("")
    }
    Write-Lines $ParticleFile $p.ToArray()
    Write-Clear "O09.TXT CREATED (UNICODE)" -Color Yellow
}

# ============================================================
# 7. LOAD FROM EXTERNAL FILES + HARD FALLBACK
# ============================================================
Show-Section "LOAD FROM EXTERNAL FILES"

$FallbackIU         = @(Read-Words $FallbackIUFile)
$FallbackTransport  = @(Read-Words $FallbackTransportFile)
$FallbackMovement   = @(Read-Words $FallbackMovementFile)
$FallbackAtmosphere = @(Read-Words $FallbackAtmosphereFile)

$DefaultPerson     = @(Read-Patterns $DefaultPersonFile)
$DefaultTransport  = @(Read-Patterns $DefaultTransportFile)
$DefaultMovement   = @(Read-Patterns $DefaultMovementFile)
$DefaultAtmosphere = @(Read-Patterns $DefaultAtmosphereFile)

if ($FallbackIU.Count -lt 2)         { $FallbackIU = $HardFallbackIU }
if ($FallbackTransport.Count -lt 2)  { $FallbackTransport = $HardFallbackTransport }
if ($FallbackMovement.Count -lt 2)   { $FallbackMovement = $HardFallbackMovement }
if ($FallbackAtmosphere.Count -lt 2) { $FallbackAtmosphere = $HardFallbackAtmosphere }

if ($DefaultPerson.Count -lt 2)      { $DefaultPerson = $HardDefaultPerson }
if ($DefaultTransport.Count -lt 2)   { $DefaultTransport = $HardDefaultTransport }
if ($DefaultMovement.Count -lt 2)    { $DefaultMovement = $HardDefaultMovement }
if ($DefaultAtmosphere.Count -lt 2)  { $DefaultAtmosphere = $HardDefaultAtmosphere }

Write-Clear "FALLBACK_IU         : $($FallbackIU.Count)" -Color White
Write-Clear "FALLBACK_TRANSPORT  : $($FallbackTransport.Count)" -Color White
Write-Clear "FALLBACK_MOVEMENT   : $($FallbackMovement.Count)" -Color White
Write-Clear "FALLBACK_ATMOSPHERE : $($FallbackAtmosphere.Count)" -Color White
Write-Clear "DEFAULT_PERSON      : $($DefaultPerson.Count)" -Color White
Write-Clear "DEFAULT_TRANSPORT   : $($DefaultTransport.Count)" -Color White
Write-Clear "DEFAULT_MOVEMENT    : $($DefaultMovement.Count)" -Color White
Write-Clear "DEFAULT_ATMOSPHERE  : $($DefaultAtmosphere.Count)" -Color White

# ============================================================
# 8. LOAD PARTICLE FILE (O09.TXT)
# ============================================================
Show-Section "LOAD PARTICLE FILE (O09.TXT)"

$ParticleData=@{PERSON=@();TRANSPORT=@();MOVEMENT=@();ATMOSPHERE=@()}
$section=$null
foreach($line in [System.IO.File]::ReadAllLines($ParticleFile,$UNICODE)) {
    $v=$line.Trim()
    if(!$v -or $v.StartsWith("#")) {continue}
    if($v -match '^\[([A-Za-z]+)\]$') {$section=$Matches[1].ToUpperInvariant();continue}
    if($section -and $ParticleData.ContainsKey($section)) {$ParticleData[$section]+= $v}
}
foreach($key in @('PERSON','TRANSPORT','MOVEMENT','ATMOSPHERE')) {
    if($ParticleData[$key].Count -eq 0) {$ParticleData[$key]=$ParticleDefaults[$key]}
}
$PersonSuffixes     = @($ParticleData.PERSON)
$TransportSuffixes  = @($ParticleData.TRANSPORT)
$MovementSuffixes   = @($ParticleData.MOVEMENT)
$AtmosphereSuffixes = @($ParticleData.ATMOSPHERE)

Write-Clear "PERSON suffixes     : $($PersonSuffixes.Count)" -Color White
Write-Clear "TRANSPORT suffixes  : $($TransportSuffixes.Count)" -Color White
Write-Clear "MOVEMENT suffixes   : $($MovementSuffixes.Count)" -Color White
Write-Clear "ATMOSPHERE suffixes : $($AtmosphereSuffixes.Count)" -Color White

# ============================================================
# 9. INPUT VALIDATION
# ============================================================
Show-Section "INPUT VALIDATION"
$required=@($IUFile,$TransportFile,$MovementFile,$AtmosphereFile,$TemplateFile)
foreach($f in $TextFiles) {$required += $f.Path}
$missing=@($required | Where-Object {!(Test-Path -LiteralPath $_ -PathType Leaf)})
if($missing.Count) {
    Write-Clear "MISSING FILES:" -Color Red
    $missing | ForEach-Object {Write-Clear $_ -Color Yellow}
    throw "INPUT FILE CHECK FAILED."
}

$SourceBuilder=New-Object System.Text.StringBuilder
foreach($f in $TextFiles) {
    $t=[System.IO.File]::ReadAllText($f.Path,$UNICODE)
    [void]$SourceBuilder.AppendLine($t)
    Write-Clear "$($f.Code).TXT loaded: $($t.Length) chars" -Color White
}
$SourceText=$SourceBuilder.ToString()

# ============================================================
# 10. EXTRACT PATTERNS
# ============================================================
Show-Section "EXTRACT PATTERNS"

function Test-IsVerbOrAdjective([string]$Word) {
    $verbSuffixes = @('다','요','네','죠','지','고','며','서','면','야','라','자','냐','니','까','ㅂ니다','습니다','ㅂ니까','습니까','았다','었다','였다','했다','갔다','왔다','났다','섰다','봤다','줬다','켰다','웠다','렸다','렀다','쳤다','겼다','녔다','뤘다','꿨다','꼈다','뗐다','쨌다','폈다')
    foreach($s in $verbSuffixes) {
        if ($Word.EndsWith($s)) { return $true }
    }
    return $false
}

function Extract-Patterns([string]$Text,[string[]]$Suffixes,[int]$Min=2,[int]$Max=8) {
    $set=New-Object 'System.Collections.Generic.HashSet[string]'
    foreach($m in [regex]::Matches($Text,'[가-힣]{2,8}')) {
        $w=$m.Value
        if($w.Length -lt $Min -or $w.Length -gt $Max) {continue}
        if (-not (Test-IsVerbOrAdjective $w)) {continue}
        foreach($s in $Suffixes) {
            if($s -and $w.EndsWith($s) -and $w.Length -gt $s.Length) {[void]$set.Add($w);break}
        }
    }
    return @($set)
}

function Update-PatternFile([string]$Path,[string[]]$Defaults,[string[]]$Extracted,[string]$Title) {
    $old=@(Read-Patterns $Path)
    $merged=New-Object 'System.Collections.Generic.List[string]'
    $seen=New-Object 'System.Collections.Generic.HashSet[string]'
    foreach($v in (@($Defaults)+@($old)+@($Extracted))) {
        if($v -and -not $v.StartsWith("#") -and $v.Length -ge 2 -and $seen.Add($v)) {
            $merged.Add($v)
        }
    }
    $lines=New-Object 'System.Collections.Generic.List[string]'
    $lines.Add("# $Title")
    $lines.Add("# DEFAULT + EXISTING + EXTRACTED")
    $lines.Add("")
    foreach($v in $merged) {$lines.Add($v)}
    Write-Lines $Path $lines.ToArray()
    return $merged.ToArray()
}

$EP=Extract-Patterns $SourceText $PersonSuffixes 2 6
$ET=Extract-Patterns $SourceText $TransportSuffixes 2 8
$EM=Extract-Patterns $SourceText $MovementSuffixes 2 6
$EA=Extract-Patterns $SourceText $AtmosphereSuffixes 2 6

$PersonPatterns     = @(Update-PatternFile $PersonPatternFile $DefaultPerson $EP "PERSON PATTERNS")
$TransportPatterns  = @(Update-PatternFile $TransportPatternFile $DefaultTransport $ET "TRANSPORT PATTERNS")
$MovementPatterns   = @(Update-PatternFile $MovementPatternFile $DefaultMovement $EM "MOVEMENT PATTERNS")
$AtmospherePatterns = @(Update-PatternFile $AtmospherePatternFile $DefaultAtmosphere $EA "ATMOSPHERE PATTERNS")

if ($PersonPatterns.Count -lt 2)     { $PersonPatterns = $HardDefaultPerson }
if ($TransportPatterns.Count -lt 2)  { $TransportPatterns = $HardDefaultTransport }
if ($MovementPatterns.Count -lt 2)   { $MovementPatterns = $HardDefaultMovement }
if ($AtmospherePatterns.Count -lt 2) { $AtmospherePatterns = $HardDefaultAtmosphere }

Write-Clear "PERSON PATTERNS     : $($PersonPatterns.Count)" -Color Green
Write-Clear "TRANSPORT PATTERNS  : $($TransportPatterns.Count)" -Color Green
Write-Clear "MOVEMENT PATTERNS   : $($MovementPatterns.Count)" -Color Green
Write-Clear "ATMOSPHERE PATTERNS : $($AtmospherePatterns.Count)" -Color Green

$candidate=New-Object 'System.Collections.Generic.List[string]'
$candidate.Add("EXTRACTED CANDIDATES")
$candidate.Add("DATE: "+(Get-Date -Format "yyyy-MM-dd HH:mm:ss"))
$candidate.Add("EULER SEED: $EulerSeed")
$candidate.Add("CALC SEED: $CalcSeed")
$candidate.Add("COMBINED SEED: $CombinedSeed")
$candidate.Add("HANGUL EULER: $HangulEuler")
$candidate.Add("HANGUL SQRT: $HangulSqrt")
$candidate.Add("HANGUL CALC: $HangulCalc")
foreach($pair in @(@{N="PERSON";A=$EP},@{N="TRANSPORT";A=$ET},@{N="MOVEMENT";A=$EM},@{N="ATMOSPHERE";A=$EA})) {
    $candidate.Add("=== $($pair.N) ===")
    foreach($v in $pair.A) {$candidate.Add($v)}
}
Write-Lines $CandidateFile $candidate.ToArray()

# ============================================================
# 11. SAFE REGEX + WORD ARRAYS
# ============================================================
Show-Section "SAFE REGEX + WORD ARRAYS"
function Make-Regex([string[]]$Values) {
    $a=@($Values | Where-Object {$_ -and -not $_.StartsWith("#")} | Sort-Object {$_.Length} -Descending | ForEach-Object {[regex]::Escape($_)})
    if(!$a.Count) {return '(?!)'}
    return ($a -join '|')
}
$script:PersonRegex=Make-Regex $PersonPatterns
$script:TransportRegex=Make-Regex $TransportPatterns
$script:MovementRegex=Make-Regex $MovementPatterns
$script:AtmosphereRegex=Make-Regex $AtmospherePatterns

$IUWords=@(Read-Words $IUFile)
$TransportWords=@(Read-Words $TransportFile)
$MovementWords=@(Read-Words $MovementFile)
$AtmosphereWords=@(Read-Words $AtmosphereFile)

if($IUWords.Count -lt 10)         { $IUWords = $FallbackIU }
if($TransportWords.Count -lt 10)  { $TransportWords = $FallbackTransport }
if($MovementWords.Count -lt 10)   { $MovementWords = $FallbackMovement }
if($AtmosphereWords.Count -lt 10) { $AtmosphereWords = $FallbackAtmosphere }

if($PersonPatterns.Count -lt 10)     { $PersonPatterns = $DefaultPerson }
if($TransportPatterns.Count -lt 10)  { $TransportPatterns = $DefaultTransport }
if($MovementPatterns.Count -lt 10)   { $MovementPatterns = $DefaultMovement }
if($AtmospherePatterns.Count -lt 10) { $AtmospherePatterns = $DefaultAtmosphere }

Write-Host ""
Write-Host "=== 8 VARIABLE SOURCES ===" -ForegroundColor Cyan
Write-Clear "IU WORDS         : $($IUWords.Count)" -Color White
Write-Clear "TRANSPORT WORDS  : $($TransportWords.Count)" -Color White
Write-Clear "MOVEMENT WORDS   : $($MovementWords.Count)" -Color White
Write-Clear "ATMOSPHERE WORDS : $($AtmosphereWords.Count)" -Color White
Write-Clear "PERSON PATTERNS  : $($PersonPatterns.Count)" -Color White
Write-Clear "TRANSPORT PATTERNS: $($TransportPatterns.Count)" -Color White
Write-Clear "MOVEMENT PATTERNS: $($MovementPatterns.Count)" -Color White
Write-Clear "ATMOSPHERE PATTERNS: $($AtmospherePatterns.Count)" -Color White

# ============================================================
# 12. BACKUP TEMPLATES
# ============================================================
Show-Section "BACKUP TEMPLATES"
if(!(Test-Path -LiteralPath $BaseTemplateFile -PathType Leaf)) {Copy-Item -LiteralPath $TemplateFile -Destination $BaseTemplateFile}
$stamp=Get-Date -Format "yyyyMMdd_HHmmss_fff"
$BackupFile=Join-Path $BackupPath "OAD0004_TEMPLATES_BACKUP_$stamp.txt"
Copy-Item -LiteralPath $TemplateFile -Destination $BackupFile
$BaseTemplates=@(Read-Lines $BaseTemplateFile)
Write-Clear "Backup: $BackupFile" -Color Yellow
Write-Clear "Base templates: $($BaseTemplates.Count)" -Color White

# ============================================================
# 13. SENTENCE ANALYSIS
# ============================================================
function Convert-ToTemplate([string]$Sentence) {
    if([string]::IsNullOrWhiteSpace($Sentence)) {return $null}
    $s=$Sentence.Trim() -replace '^\s*[\[\(]?\d+[\]\)\.\-]\s*',''
    $s=[regex]::Replace($s,$script:PersonRegex,'{4}')
    $s=[regex]::Replace($s,$script:TransportRegex,'{5}')
    $s=[regex]::Replace($s,$script:MovementRegex,'{6}')
    $s=[regex]::Replace($s,$script:AtmosphereRegex,'{7}')
    $s=[regex]::Replace($s,$script:PersonRegex,'{0}')
    $s=[regex]::Replace($s,$script:TransportRegex,'{1}')
    $s=[regex]::Replace($s,$script:MovementRegex,'{2}')
    $s=[regex]::Replace($s,$script:AtmosphereRegex,'{3}')
    $s=$s -replace '\s+',' '
    if($s -notmatch '\{[0-7]\}') {return $null}
    $s=$s -replace '[.!?。！？]+$',''
    if($s.Length -lt 5) {return $null}
    return $s
}

function Analyze-Source([string]$Code,[string]$Name,[string]$Path) {
    Show-Section "ANALYZING $Code : $Name"
    $raw=[System.IO.File]::ReadAllText($Path,$UNICODE)
    $sentences=@([regex]::Split($raw,'(?<=[.!?。！？])\s+|\r\n|\n|\r') | ForEach-Object {$_.Trim()} | Where-Object {$_.Length -gt 0})
    $period=New-Object 'System.Collections.Generic.List[string]'
    $quote=New-Object 'System.Collections.Generic.List[string]'
    $comma=New-Object 'System.Collections.Generic.List[string]'
    $hyphen=New-Object 'System.Collections.Generic.List[string]'
    $other=New-Object 'System.Collections.Generic.List[string]'
    $converted=New-Object 'System.Collections.Generic.List[string]'
    foreach($s in $sentences) {
        $matched=$false
        if($s -match '[.!?。！？]') {$period.Add($s);$matched=$true}
        if($s -match '["''“”‘’]') {$quote.Add($s);$matched=$true}
        if($s -match '[,，]') {$comma.Add($s);$matched=$true}
        if($s -match '[-‐‒–—－]') {$hyphen.Add($s);$matched=$true}
        if(!$matched) {$other.Add($s)}
        $ct=Convert-ToTemplate $s
        if($ct) {$converted.Add($ct)}
    }
    $folder=Join-Path $PunctuationPath $Code
    $null=New-Item -ItemType Directory -Path $folder -Force
    Write-Lines (Join-Path $folder "ALL_SENTENCES.txt") $sentences
    Write-Lines (Join-Path $folder "PERIOD.txt") $period.ToArray()
    Write-Lines (Join-Path $folder "QUOTATION.txt") $quote.ToArray()
    Write-Lines (Join-Path $folder "COMMA.txt") $comma.ToArray()
    Write-Lines (Join-Path $folder "HYPHEN.txt") $hyphen.ToArray()
    Write-Lines (Join-Path $folder "UNCLASSIFIED.txt") $other.ToArray()
    Write-Lines (Join-Path $folder "CONVERTED_TEMPLATES.txt") $converted.ToArray()
    Write-Clear "$Code TOTAL=$($sentences.Count) CONVERTED=$($converted.Count)" -Color Green
    return [PSCustomObject]@{
        Code=$Code;Name=$Name;Total=$sentences.Count;Period=$period.Count
        Quotation=$quote.Count;Comma=$comma.Count;Hyphen=$hyphen.Count
        Unclassified=$other.Count;Converted=$converted.ToArray()
    }
}

$Analysis=New-Object 'System.Collections.Generic.List[object]'
$ConvertedAll=New-Object 'System.Collections.Generic.List[string]'
foreach($f in $TextFiles) {
    $r=Analyze-Source $f.Code $f.Name $f.Path
    $Analysis.Add($r)
    foreach($v in $r.Converted) {$ConvertedAll.Add($v)}
}

# ============================================================
# 14. GRAMMATICALLY CORRECT FALLBACK TEMPLATES
# ============================================================
$FallbackTemplatesAll8 = @(
    '{4} {0}를 떠올리며 {1}에서 {3} 풍경을 바라보고 {2}, {5} 근처에서는 {7} 마음으로 {6}'
    '{4} {0}를 생각하며 {1}까지 이동했고, {3} 거리에서 {2}; {5} 주변에서는 {7} 기분으로 {6}'
    '{4} {1}에서 {3} 풍경을 살피며 {2}, {0}의 소식은 {5} 근처에서 {7} 마음으로 {6}'
    '{4} {0}를 기다리며 {1}을 지나 {3} 길을 따라 {2}; {5}에서는 {7} 표정으로 {6}'
    '{4} {1} 근처에서 {0}를 떠올리고 {3} 하늘 아래 {2}, {5} 앞에서는 {7} 마음으로 {6}'
    '{4} {0}와 관련된 기록을 {1}에서 확인한 뒤 {3} 분위기 속에서 {2}; {5}에서는 {7} 태도로 {6}'
    '{4} {1}을 바라보며 {0}를 생각했고 {3} 풍경 속으로 {2}, {5} 주변에서는 {7} 마음으로 {6}'
    '{4} {0}에게 연락하려고 {1}로 향해 {3} 길을 지나 {2}; {5} 근처에서는 {7} 표정으로 {6}'
    '{4} {1}에서 {0}의 흔적을 찾으며 {3} 주변을 살펴보고 {2}, {5}에서는 {7} 기분으로 {6}'
    '{4} {0}를 기억한 채 {1}를 따라 {3} 거리를 걸으며 {2}; {5} 앞에서는 {7} 마음으로 {6}'
    '{4} {1}에 도착해 {0}를 떠올렸고 {3} 풍경을 지나 {2}, {5} 안쪽에서는 {7} 태도로 {6}'
    '{4} {0}를 생각하는 동안 {1}에서 {3} 공기를 느끼며 {2}; {5} 근처에서는 {7} 마음으로 {6}'
    '{4} {1} 주변에서 {0}에 관한 단서를 찾고 {3} 길을 따라 {2}, {5}에서는 {7} 표정으로 {6}'
    '{4} {0}를 떠올리며 {1}을 벗어나 {3} 골목으로 {2}; {5} 앞에서는 {7} 마음으로 {6}'
    '{4} {1}에서 {3} 풍경을 기록하고 {0}에게 전할 말을 정리한 뒤 {2}; {5}에서는 {7} 기분으로 {6}'
    '{4} {0}를 생각하며 {1} 근처를 살피고 {3} 공기 속에서 {2}, {5} 방향으로는 {7} 태도로 {6}'
)

# ============================================================
# 15. TEMPLATE FILTER
# ============================================================
Show-Section "TEMPLATE FILTER"
$merged=@(@($BaseTemplates)+@($ConvertedAll.ToArray())+@($FallbackTemplatesAll8) | ForEach-Object {$_.Trim()} | Where-Object {$_ -and -not $_.StartsWith("#") -and $_ -match '\{[0-7]\}'} | Select-Object -Unique)
Write-Lines $TemplateFile $merged
$AllTemplates=@(Read-Lines $TemplateFile | Where-Object {$_ -match '\{[0-7]\}'} | Select-Object -Unique)

$TemplatesAll8 = @($AllTemplates | Where-Object {
    $_ -match '\{0\}' -and $_ -match '\{1\}' -and $_ -match '\{2\}' -and $_ -match '\{3\}' -and
    $_ -match '\{4\}' -and $_ -match '\{5\}' -and $_ -match '\{6\}' -and $_ -match '\{7\}'
})

if ($TemplatesAll8.Count -eq 0) {
    Write-Clear "NO TEMPLATES WITH ALL 8 - USING FALLBACK" -Color Yellow
    $TemplatesAll8 = $FallbackTemplatesAll8
    $AllTemplates = @($AllTemplates + $FallbackTemplatesAll8 | Select-Object -Unique)
    Write-Lines $TemplateFile $AllTemplates
}

Write-Clear "Total templates       : $($AllTemplates.Count)" -Color White
Write-Clear "Templates with ALL 8  : $($TemplatesAll8.Count)" -Color Green

# ============================================================
# 16. GENERATION ENGINE (E-SEED + MIXED-RADIX FOR LOOP)
# ============================================================
Show-Section "GENERATION ENGINE - E CONSTANT"

function Shuffle-Array([object[]]$Items) {
    $a = @($Items)
    for ($i = $a.Count - 1; $i -gt 0; $i--) {
        $j = $script:Random.Next(0, $i + 1)
        $tmp = $a[$i]
        $a[$i] = $a[$j]
        $a[$j] = $tmp
    }
    return $a
}

# Merge source data with hard fallbacks so each dimension has enough choices.
function Merge-Unique([string[]]$Primary, [string[]]$Fallback) {
    $list = New-Object 'System.Collections.Generic.List[string]'
    $seen = New-Object 'System.Collections.Generic.HashSet[string]'
    foreach ($value in (@($Primary) + @($Fallback))) {
        if (-not [string]::IsNullOrWhiteSpace($value)) {
            $v = $value.Trim()
            if ($seen.Add($v)) { $list.Add($v) }
        }
    }
    return $list.ToArray()
}

$IUSet = @(Shuffle-Array (Merge-Unique $IUWords $HardFallbackIU))
$TransportSet = @(Shuffle-Array (Merge-Unique $TransportWords $HardFallbackTransport))
$MovementSet = @(Shuffle-Array (Merge-Unique $MovementWords $HardFallbackMovement))
$AtmosphereSet = @(Shuffle-Array (Merge-Unique $AtmosphereWords $HardFallbackAtmosphere))
$PersonPatSet = @(Shuffle-Array (Merge-Unique $PersonPatterns $HardDefaultPerson))
$TransportPatSet = @(Shuffle-Array (Merge-Unique $TransportPatterns $HardDefaultTransport))
$MovementPatSet = @(Shuffle-Array (Merge-Unique $MovementPatterns $HardDefaultMovement))
$AtmospherePatSet = @(Shuffle-Array (Merge-Unique $AtmospherePatterns $HardDefaultAtmosphere))
$TemplateSet = @(Shuffle-Array $TemplatesAll8)

# Enforce the eight-dimension requirement.
$dimensionCounts = @(
    $IUSet.Count, $TransportSet.Count, $MovementSet.Count, $AtmosphereSet.Count,
    $PersonPatSet.Count, $TransportPatSet.Count, $MovementPatSet.Count,
    $AtmospherePatSet.Count, $TemplateSet.Count
)
foreach ($count in $dimensionCounts) {
    if ($count -lt 1) { throw "A generation dimension is empty. Check the input and fallback files." }
}

Write-Clear "IU WORDS         : $($IUSet.Count)" -Color White
Write-Clear "TRANSPORT WORDS  : $($TransportSet.Count)" -Color White
Write-Clear "MOVEMENT WORDS   : $($MovementSet.Count)" -Color White
Write-Clear "ATMOSPHERE WORDS : $($AtmosphereSet.Count)" -Color White
Write-Clear "PERSON PATTERNS  : $($PersonPatSet.Count)" -Color White
Write-Clear "TRANSPORT PATTERNS: $($TransportPatSet.Count)" -Color White
Write-Clear "MOVEMENT PATTERNS : $($MovementPatSet.Count)" -Color White
Write-Clear "ATMOSPHERE PATTERNS: $($AtmospherePatSet.Count)" -Color White
Write-Clear "TEMPLATES        : $($TemplateSet.Count)" -Color White

$Target = 5369
$Unique = New-Object 'System.Collections.Generic.HashSet[string]'
$FinalList = New-Object 'System.Collections.Generic.List[string]'
$Attempts = 0
$Started = Get-Date

# Mixed-radix Cartesian traversal: every index tuple is visited once.
# The template index is the fastest-changing dimension.
$TemplateCount = [int64]$TemplateSet.Count
$IUCount = [int64]$IUSet.Count
$TransCount = [int64]$TransportSet.Count
$MoveCount = [int64]$MovementSet.Count
$AtmoCount = [int64]$AtmosphereSet.Count
$PersonPatCount = [int64]$PersonPatSet.Count
$TransPatCount = [int64]$TransportPatSet.Count
$MovePatCount = [int64]$MovementPatSet.Count
$AtmoPatCount = [int64]$AtmospherePatSet.Count

$CombinationSpace = [int64]1
$CombinationSpaceCapped = $false
foreach ($count in @($TemplateCount,$IUCount,$TransCount,$MoveCount,$AtmoCount,$PersonPatCount,$TransPatCount,$MovePatCount,$AtmoPatCount)) {
    if ($CombinationSpace -gt [int64][Math]::Ceiling(5000000.0 / $count)) {
        $CombinationSpace = 5000001
        $CombinationSpaceCapped = $true
        break
    }
    $CombinationSpace *= $count
}
$AttemptLimit = [int64][Math]::Min([double]$CombinationSpace, 5000000.0)

Write-Clear "TARGET            : $Target" -Color Cyan
Write-Clear ("COMBINATION SPACE : {0}{1}" -f $CombinationSpace, $(if($CombinationSpaceCapped){" or more"}else{""})) -Color White
Write-Clear "ATTEMPT LIMIT     : $AttemptLimit" -Color White
Write-Clear "GENERATING..." -Color Cyan

for ([int64]$combo = 0; $combo -lt $AttemptLimit -and $Unique.Count -lt $Target; $combo++) {
    $work = [int64]$combo

    $ti = [int]($work % $TemplateCount); $work = [int64][Math]::Floor($work / $TemplateCount)
    $i0 = [int]($work % $IUCount);       $work = [int64][Math]::Floor($work / $IUCount)
    $i1 = [int]($work % $TransCount);    $work = [int64][Math]::Floor($work / $TransCount)
    $i2 = [int]($work % $MoveCount);     $work = [int64][Math]::Floor($work / $MoveCount)
    $i3 = [int]($work % $AtmoCount);     $work = [int64][Math]::Floor($work / $AtmoCount)
    $i4 = [int]($work % $PersonPatCount);$work = [int64][Math]::Floor($work / $PersonPatCount)
    $i5 = [int]($work % $TransPatCount); $work = [int64][Math]::Floor($work / $TransPatCount)
    $i6 = [int]($work % $MovePatCount);  $work = [int64][Math]::Floor($work / $MovePatCount)
    $i7 = [int]($work % $AtmoPatCount)

    $template = [string]$TemplateSet[$ti]
    $sentence = $template.Replace("{0}",[string]$IUSet[$i0])
    $sentence = $sentence.Replace("{1}",[string]$TransportSet[$i1])
    $sentence = $sentence.Replace("{2}",[string]$MovementSet[$i2])
    $sentence = $sentence.Replace("{3}",[string]$AtmosphereSet[$i3])
    $sentence = $sentence.Replace("{4}",[string]$PersonPatSet[$i4])
    $sentence = $sentence.Replace("{5}",[string]$TransportPatSet[$i5])
    $sentence = $sentence.Replace("{6}",[string]$MovementPatSet[$i6])
    $sentence = $sentence.Replace("{7}",[string]$AtmospherePatSet[$i7])

    if ($sentence -match '\{\d+\}') { continue }
    if ($sentence -match '#') { continue }

    $sentence = ($sentence.Trim() -replace '\s+',' ') -replace '[.!?。！？]+$',''
    if ([string]::IsNullOrWhiteSpace($sentence) -or $sentence.Length -lt 5) { continue }
    $sentence = $sentence + "."

    $Attempts++
    if ($Unique.Add($sentence)) {
        $FinalList.Add($sentence)
    }

    if (($Attempts % 1000) -eq 0) {
        $elapsed = ((Get-Date) - $Started).TotalSeconds
        $rate = if ($elapsed -gt 0) { [Math]::Round($Unique.Count / $elapsed,1) } else { 0 }
        $pct = [Math]::Min(100,($Unique.Count / [double]$Target) * 100)
        Write-Progress -Activity "Generating unique sentences" -Status "$($Unique.Count)/$Target | attempts=$Attempts | $rate unique/s" -PercentComplete $pct
    }
}

Write-Progress -Activity "Generating unique sentences" -Completed
$Final = @($FinalList.ToArray())
$ElapsedSeconds = [Math]::Round(((Get-Date) - $Started).TotalSeconds,2)
Write-Clear "GENERATION FINISHED: UNIQUE=$($Final.Count), ATTEMPTS=$Attempts, TIME=${ElapsedSeconds}s" -Color Green

if ($Final.Count -lt $Target) {
    Write-Clear "TARGET NOT REACHED: $($Final.Count)/$Target" -Color Yellow
    Write-Clear "Increase source/fallback pool sizes or template count." -Color Yellow
}
if ($Final.Count -eq 0) { throw "NO SENTENCES GENERATED." }

# ============================================================
# 17. SAVE OUTPUT (UNICODE)
# ============================================================
Show-Section "SAVE OUTPUT"
$OutFile=Join-Path $OutputPath "O_OUT_3453.4837.txt"
if(Test-Path -LiteralPath $OutFile) {
    $OutFile=Join-Path $OutputPath ("O_OUT_3453.4837_"+(Get-Date -Format "yyyyMMdd_HHmmss_fff")+".txt")
}
$outLines=New-Object 'System.Collections.Generic.List[string]'
$n=1
foreach($s in $Final) {
    $outLines.Add(("[{0:D5}] {1}" -f $n,$s))
    $n++
}
Write-Lines $OutFile $outLines.ToArray()
Write-Clear "Saved (UNICODE): $OutFile" -Color Yellow

# ============================================================
# 18. REPORTS (UNICODE)
# ============================================================
Show-Section "REPORTS"

$AnalysisReport=New-Object 'System.Collections.Generic.List[string]'
$AnalysisReport.Add("MULTI TEXT ANALYSIS REPORT")
$AnalysisReport.Add("==========================")
foreach($r in $Analysis) {
    $line1 = "SOURCE: " + $r.Code + ".TXT / " + $r.Name
    $line2 = "TOTAL=" + $r.Total + " PERIOD=" + $r.Period + " QUOTE=" + $r.Quotation + " COMMA=" + $r.Comma + " HYPHEN=" + $r.Hyphen + " OTHER=" + $r.Unclassified + " CONVERTED=" + $r.Converted.Count
    $AnalysisReport.Add($line1)
    $AnalysisReport.Add($line2)
}
Write-Lines (Join-Path $PunctuationPath "ALL_ANALYSIS_REPORT.txt") $AnalysisReport.ToArray()

$Report=New-Object 'System.Collections.Generic.List[string]'
$Report.Add("GENERATION REPORT (E CONSTANT / 8 VARIABLES / TARGET 5369)")
$Report.Add("========================================")
$Report.Add("DATE: " + (Get-Date -Format "yyyy-MM-dd HH:mm:ss"))
$Report.Add("E VALUE: " + $EulerE)
$Report.Add("E SCALED: " + $EulerScaled)
$Report.Add("E SERIES TERMS: 19")
$Report.Add("")
$Report.Add("--- EULER NUMBER e (SERIES ALGORITHM) ---")
$Report.Add("BASE            : " + $Base496)
$Report.Add("E CONSTANT e    : " + $EulerE)
$Report.Add("Pi              : " + $PiValue)
$Report.Add("E SERIES TERMS  : 19")
$Report.Add("EULER RESULT    : " + $EulerResult)
$Report.Add("SQRT RESULT     : " + $SqrtResult)
$Report.Add("HANGUL EULER    : " + $HangulEuler + " (U+" + ([int][char]$HangulEuler).ToString("X4") + ")")
$Report.Add("HANGUL SQRT     : " + $HangulSqrt + " (U+" + ([int][char]$HangulSqrt).ToString("X4") + ")")
$Report.Add("EULER SEED      : " + $EulerSeed)
$Report.Add("")
$Report.Add("--- E-CONSTANT SEED DERIVATION ---")
$Report.Add("STEP A (e)      : " + $CalcA)
$Report.Add("STEP B (e*1e9)  : " + $CalcB)
$Report.Add("STEP C (e*496)  : " + $CalcC)
$Report.Add("STEP D (+sqrt)  : " + $CalcD)
$Report.Add("CALC RESULT     : " + $CalcResult)
$Report.Add("CALC SEED       : " + $CalcSeed)
$Report.Add("HANGUL CALC     : " + $HangulCalc + " (U+" + ([int][char]$HangulCalc).ToString("X4") + ")")
$Report.Add("COMBINED SEED   : " + $CombinedSeed)
$Report.Add("")
$Report.Add("--- VARIABLE SOURCES ---")
$Report.Add("IU WORDS         : " + $IUWords.Count)
$Report.Add("TRANSPORT WORDS  : " + $TransportWords.Count)
$Report.Add("MOVEMENT WORDS   : " + $MovementWords.Count)
$Report.Add("ATMOSPHERE WORDS : " + $AtmosphereWords.Count)
$Report.Add("PERSON PATTERNS  : " + $PersonPatterns.Count)
$Report.Add("TRANSPORT PATTERNS: " + $TransportPatterns.Count)
$Report.Add("MOVEMENT PATTERNS: " + $MovementPatterns.Count)
$Report.Add("ATMOSPHERE PATTERNS: " + $AtmospherePatterns.Count)
$Report.Add("")
$Report.Add("--- EXTERNAL FILES ---")
$Report.Add("PARTICLE FILE        : " + $ParticleFile)
$Report.Add("PERSON PATTERN FILE  : " + $PersonPatternFile)
$Report.Add("TRANSPORT PATTERN    : " + $TransportPatternFile)
$Report.Add("MOVEMENT PATTERN     : " + $MovementPatternFile)
$Report.Add("ATMOSPHERE PATTERN   : " + $AtmospherePatternFile)
$Report.Add("")
$Report.Add("--- TEMPLATE STATS ---")
$Report.Add("BASE TEMPLATES       : " + $BaseTemplates.Count)
$Report.Add("CONVERTED TEMPLATES  : " + $ConvertedAll.Count)
$Report.Add("FALLBACK ALL-8       : " + $FallbackTemplatesAll8.Count)
$Report.Add("FINAL TEMPLATES      : " + $AllTemplates.Count)
$Report.Add("TEMPLATES WITH ALL 8 : " + $TemplatesAll8.Count)
$Report.Add("")
$Report.Add("--- GENERATION ---")
$Report.Add("TARGET               : " + $Target)
$Report.Add("GENERATED UNIQUE     : " + $Final.Count)
$Report.Add("ATTEMPTS             : " + $Attempts)
$Report.Add("ELAPSED SECONDS      : " + $ElapsedSeconds)
$Report.Add("COMBINATION SPACE    : " + $CombinationSpace)
$Report.Add("")
$Report.Add("--- FILES ---")
$Report.Add("TEMPLATE BACKUP      : " + $BackupFile)
$Report.Add("OUTPUT FILE          : " + $OutFile)
$ReportPath=Join-Path $OutputPath "GENERATION_REPORT.txt"
Write-Lines $ReportPath $Report.ToArray()
Write-Clear "Report (UNICODE): $ReportPath" -Color Yellow

# ============================================================
# 19. FINAL VALIDATION (FLATMAP + LINKEDHASHMAP + EULER + CALC)
# ============================================================
Show-Section "FINAL VALIDATION"

# ------------------------------------------------------------
# FLATMAP: Read saved lines, flatten to {Index, Text}
# ------------------------------------------------------------
$Saved = [System.IO.File]::ReadAllLines($OutFile, $UNICODE)

$FlatMapData = New-Object 'System.Collections.Generic.List[object]'
$lineIndex = 0
foreach($line in $Saved) {
    $lineIndex++
    $text = $line -replace '^\[\d+\]\s*',''
    $FlatMapData.Add([PSCustomObject]@{
        Index = $lineIndex
        Text  = $text
    })
}

# ------------------------------------------------------------
# LINKEDHASHMAP: Ordered dictionary (insertion order preserved)
# ------------------------------------------------------------
$LinkedHashMap = New-Object 'System.Collections.Specialized.OrderedDictionary'

$UniqueTexts = New-Object 'System.Collections.Generic.HashSet[string]'
foreach($item in $FlatMapData) {
    [void]$UniqueTexts.Add($item.Text)
}

$LinkedHashMap.Add("BASE_496",       $Base496)
$LinkedHashMap.Add("E_VALUE",        $EulerE)
$LinkedHashMap.Add("E_SCALED",       $EulerScaled)
$LinkedHashMap.Add("EULER_RESULT",   $EulerResult)
$LinkedHashMap.Add("SQRT_RESULT",    $SqrtResult)
$LinkedHashMap.Add("HANGUL_EULER",   [string]$HangulEuler)
$LinkedHashMap.Add("HANGUL_SQRT",    [string]$HangulSqrt)
$LinkedHashMap.Add("EULER_SEED",     $EulerSeed)
$LinkedHashMap.Add("CALC_RESULT",    $CalcResult)
$LinkedHashMap.Add("CALC_SEED",      $CalcSeed)
$LinkedHashMap.Add("HANGUL_CALC",    [string]$HangulCalc)
$LinkedHashMap.Add("COMBINED_SEED",  $CombinedSeed)
$LinkedHashMap.Add("SAVED",          $Saved.Count)
$LinkedHashMap.Add("FLATMAP_COUNT",  $FlatMapData.Count)
$LinkedHashMap.Add("UNIQUE",         $UniqueTexts.Count)
$LinkedHashMap.Add("DUPLICATES",     $Saved.Count - $UniqueTexts.Count)
$LinkedHashMap.Add("ATTEMPTS",       $Attempts)
$LinkedHashMap.Add("TARGET",         $Target)

# ------------------------------------------------------------
# SAVE FLATMAP (flat file: INDEX|TEXT)
# ------------------------------------------------------------
$ValidationFlatFile = Join-Path $OutputPath "VALIDATION_FLATMAP.txt"
$flatLines = New-Object 'System.Collections.Generic.List[string]'
$flatLines.Add("# FLATMAP VALIDATION DATA")
$flatLines.Add("# FORMAT: INDEX|TEXT")
$flatLines.Add("# TOTAL: " + $FlatMapData.Count)
$flatLines.Add("# E VALUE: " + $EulerE)
$flatLines.Add("# EULER SEED: " + $EulerSeed)
$flatLines.Add("# CALC SEED: " + $CalcSeed)
$flatLines.Add("# COMBINED SEED: " + $CombinedSeed)
$flatLines.Add("# HANGUL EULER: " + $HangulEuler)
$flatLines.Add("# HANGUL SQRT: " + $HangulSqrt)
$flatLines.Add("# HANGUL CALC: " + $HangulCalc)
$flatLines.Add("")
foreach($item in $FlatMapData) {
    $flatLines.Add(("{0}|{1}" -f $item.Index, $item.Text))
}
Write-Lines $ValidationFlatFile $flatLines.ToArray()

# ------------------------------------------------------------
# SAVE LINKEDHASHMAP (ordered key=value)
# ------------------------------------------------------------
$ValidationMapFile = Join-Path $OutputPath "VALIDATION_LINKEDHASHMAP.txt"
$mapLines = New-Object 'System.Collections.Generic.List[string]'
$mapLines.Add("# LINKEDHASHMAP VALIDATION DATA")
$mapLines.Add("# FORMAT: KEY=VALUE (ORDER PRESERVED)")
$mapLines.Add("# E CONSTANT SERIES + 496 ARRAY BASIS")
$mapLines.Add("# E CONSTANT ALGORITHM: e = SUM(1/n!), n=0..18 (19 terms)")
$mapLines.Add("")
foreach($key in $LinkedHashMap.Keys) {
    $mapLines.Add(("{0}={1}" -f $key, $LinkedHashMap[$key]))
}
Write-Lines $ValidationMapFile $mapLines.ToArray()

# ------------------------------------------------------------
# COMPATIBILITY: Legacy variables for downstream code
# ------------------------------------------------------------
$SavedText   = @($FlatMapData | ForEach-Object { $_.Text })
$UniqueSaved = @($UniqueTexts)
$Duplicates  = $LinkedHashMap["DUPLICATES"]

# ------------------------------------------------------------
# DISPLAY
# ------------------------------------------------------------
Write-Clear "FLATMAP ENTRIES : $($FlatMapData.Count)" -Color White
Write-Clear "FLATMAP FILE    : $ValidationFlatFile" -Color Yellow
Write-Clear "LINKEDHASH FILE : $ValidationMapFile" -Color Yellow
Write-Clear "" -Color White
Write-Clear "[LINKEDHASHMAP - ORDER PRESERVED]" -Color Cyan
foreach($key in $LinkedHashMap.Keys) {
    Write-Clear ("  {0,-15} : {1}" -f $key, $LinkedHashMap[$key]) -Color White
}

# ============================================================
# 20. FINAL DISPLAY
# ============================================================
Show-Section "FULL PROCESS COMPLETED"

Write-Clear "[EULER NUMBER e - SERIES ALGORITHM]" -Color Cyan
Write-Clear "  BASE            : $Base496" -Color White
Write-Clear "  E CONSTANT e    : $EulerE" -Color White
Write-Clear "  Pi              : $PiValue" -Color White
Write-Clear "  E SERIES TERMS  : 19" -Color White
Write-Clear "  EULER RESULT    : $EulerResult" -Color White
Write-Clear "  SQRT RESULT     : $SqrtResult" -Color White
Write-Clear ("  HANGUL EULER    : {0} (U+{1:X4})" -f $HangulEuler, [int][char]$HangulEuler) -Color Yellow
Write-Clear ("  HANGUL SQRT     : {0} (U+{1:X4})" -f $HangulSqrt, [int][char]$HangulSqrt) -Color Yellow
Write-Clear "  EULER SEED      : $EulerSeed" -Color White

Write-Clear "[E-CONSTANT SEED DERIVATION]" -Color Cyan
Write-Clear ("  STEP A (e)      : {0}" -f $CalcA) -Color White
Write-Clear ("  STEP B (e*1e9)  : {0}" -f $CalcB) -Color White
Write-Clear ("  STEP C (e*496)  : {0}" -f $CalcC) -Color White
Write-Clear ("  STEP D (C+sqrt) : {0}" -f $CalcD) -Color White
Write-Clear ("  CALC RESULT     : {0}" -f $CalcResult) -Color White
Write-Clear ("  CALC SEED       : {0}" -f $CalcSeed) -Color White
Write-Clear ("  HANGUL CALC     : {0} (U+{1:X4})" -f $HangulCalc, [int][char]$HangulCalc) -Color Yellow
Write-Clear ("  COMBINED SEED   : {0}" -f $CombinedSeed) -Color Cyan

Write-Clear "[8 VARIABLE SOURCES]" -Color Cyan
Write-Clear "  IU         : $($IUWords.Count)" -Color White
Write-Clear "  Transport  : $($TransportWords.Count)" -Color White
Write-Clear "  Movement   : $($MovementWords.Count)" -Color White
Write-Clear "  Atmosphere : $($AtmosphereWords.Count)" -Color White
Write-Clear "  Person Pat : $($PersonPatterns.Count)" -Color White
Write-Clear "  Trans Pat  : $($TransportPatterns.Count)" -Color White
Write-Clear "  Move Pat   : $($MovementPatterns.Count)" -Color White
Write-Clear "  Atmo Pat   : $($AtmospherePatterns.Count)" -Color White

Write-Clear "[EXTERNAL FILES - UNICODE]" -Color Cyan
Write-Clear "  PARTICLE FILE  : $ParticleFile" -Color White
Write-Clear "  PERSON PAT     : $PersonPatternFile" -Color White
Write-Clear "  TRANSPORT PAT  : $TransportPatternFile" -Color White
Write-Clear "  MOVEMENT PAT   : $MovementPatternFile" -Color White
Write-Clear "  ATMOSPHERE PAT : $AtmospherePatternFile" -Color White

Write-Clear "[TEMPLATES]" -Color Cyan
Write-Clear "  Total          : $($AllTemplates.Count)" -Color White
Write-Clear "  With ALL 8     : $($TemplatesAll8.Count)" -Color White

Write-Clear "[GENERATION]" -Color Cyan
Write-Clear "  SAVED          : $($Saved.Count)" -Color White
Write-Clear "  UNIQUE         : $($UniqueSaved.Count)" -Color White
Write-Clear "  DUPLICATES     : $Duplicates" -Color White
Write-Clear "  ATTEMPTS       : $Attempts" -Color White

Write-Clear "[VALIDATION FILES]" -Color Cyan
Write-Clear "  FLATMAP        : $ValidationFlatFile" -Color Yellow
Write-Clear "  LINKEDHASHMAP  : $ValidationMapFile" -Color Yellow

Write-Clear "[OUTPUT]" -Color Cyan
Write-Clear "  SENTENCES      : $OutFile" -Color Yellow
Write-Clear "  REPORT         : $ReportPath" -Color Yellow

Write-Host ""
Write-Host "========================================" -ForegroundColor Green

if($Saved.Count -ge $Target -and $Duplicates -eq 0) {
    Write-Clear "4837 UNIQUE SENTENCES SAVED (ALL 8 VARIABLES USED)." -Color Green
}
elseif($Saved.Count -ge $Target) {
    Write-Clear "TARGET REACHED but $Duplicates duplicate(s) found." -Color Yellow
}
else {
    Write-Clear "TARGET NOT REACHED. Only $($Saved.Count)/$Target sentences generated." -Color Red
}

# ============================================================
# 21. SAVE MASTER REPORT (UNICODE)
# ============================================================
Add-Report ""
Add-Report "========== ANALYSIS COMPLETED =========="
Add-Report "Analysis Time : $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')"
Add-Report "EULER SEED    : $EulerSeed"
Add-Report "CALC SEED     : $CalcSeed"
Add-Report "COMBINED SEED : $CombinedSeed"
Add-Report "HANGUL EULER  : $HangulEuler"
Add-Report "HANGUL SQRT   : $HangulSqrt"
Add-Report "HANGUL CALC   : $HangulCalc"
Add-Report "Output File   : $OutFile"
Add-Report "Report File   : $ReportPath"
Add-Report "FlatMap File  : $ValidationFlatFile"
Add-Report "LinkedHash File: $ValidationMapFile"

$MasterReportPath = Join-Path $OutputPath "MASTER_REPORT.txt"
$report | Set-Content -LiteralPath $MasterReportPath -Encoding UNICODE

Write-Clear "========== COMPLETE ==========" -Color Green
Write-Clear "Master Report : $MasterReportPath" -Color Cyan


