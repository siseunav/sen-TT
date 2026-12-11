<#
    POPOR 0.1
    PowerShell Native Edition
    - No external programs
    - No Token parameter
    - Character-string input
    - Direct keyword indexing
    - PowerShell-native dot score
#>

#requires -Version 5.1

[CmdletBinding()]
param(
    [string]$BasePath = "A:\ingOO",
    [string]$ProjectFile = "A:\ingOO\DATE-T-.POR"
)

$ErrorActionPreference = "Stop"

# ------------------------------------------------------------
# 1. GLOBAL SETTINGS
# ------------------------------------------------------------

$script:Version = "0.1"
$script:Items = New-Object 'System.Collections.Generic.List[object]'
$script:Cursor = 0
$script:Stopped = $false

$script:NoteNames = @("도", "레", "미", "파", "솔", "라", "시")

$script:NoteMap = @{
    "도" = "C"
    "레" = "D"
    "미" = "E"
    "파" = "F"
    "솔" = "G"
    "라" = "A"
    "시" = "B"
}

# ------------------------------------------------------------
# 2. ALL ALLOWED KEYWORDS
# ------------------------------------------------------------

$script:Keywords = @(
    "도", "레", "미", "파", "솔", "라", "시",
    "도샾", "레샾", "미샾", "파샾", "솔샾", "라샾", "시샾",
    "도플랫", "레플랫", "미플랫", "파플랫", "솔플랫", "라플랫", "시플랫",
    "도쉼표", "레쉼표", "미쉼표", "파쉼표", "솔쉼표", "라쉼표", "시쉼표",
    "도돌임표", "마침표", "높은음자리표", "낮은음자리표",
    "간주", "중주", "반주",
    "빠르게", "느리게", "더빠르게", "더느리게"
)

$script:MatchKeywords = @(
    $script:Keywords | Sort-Object { $_.Length } -Descending
)

# ------------------------------------------------------------
# 3. KEYWORD TABLE (NO HASH / NO STRING-LENGTH LIMIT)
# ------------------------------------------------------------

$script:KeywordTable = @{}
foreach ($word in $script:Keywords) {
    $script:KeywordTable[$word] = $true
}

# ------------------------------------------------------------
# 5. KEYWORD DISPLAY NAME
# ------------------------------------------------------------

function Get-POPORDisplayName {
    param([string]$Value)

    switch ($Value) {
        "더빠르게" { return "더 빠르게" }
        "더느리게" { return "더 느리게" }
        default    { return $Value }
    }
}

# ------------------------------------------------------------
# 6. CONVERT ONE MATCHED STRING TO AN ITEM
# ------------------------------------------------------------

function New-POPORItem {
    param(
        [Parameter(Mandatory = $true)]
        [string]$Text
    )

    $name = $Text
    $display = Get-POPORDisplayName -Value $name
    $type = "Command"
    $value = $name

    if ($script:NoteMap.ContainsKey($name)) {
        $type = "Note"
        $value = $script:NoteMap[$name]
    }
    elseif ($name -match '^(도|레|미|파|솔|라|시)(샾|플랫|쉼표)$') {
        if ($Matches[2] -eq "쉼표") {
            $type = "Rest"
            $value = "REST"
        }
        elseif ($Matches[2] -eq "샾") {
            $type = "Sharp"
            $value = "#"
        }
        else {
            $type = "Flat"
            $value = "b"
        }
    }
    elseif ($name -eq "높은음자리표") {
        $type = "TrebleClef"
        $value = "TREBLE"
    }
    elseif ($name -eq "낮은음자리표") {
        $type = "BassClef"
        $value = "BASS"
    }
    elseif ($name -eq "도돌임표") {
        $type = "Repeat"
        $value = "REPEAT"
    }
    elseif ($name -eq "마침표") {
        $type = "End"
        $value = "END"
    }
    elseif ($name -in @("간주", "중주", "반주")) {
        $type = "Section"
        $value = $name
    }
    elseif ($name -in @("빠르게", "느리게", "더빠르게", "더느리게")) {
        $type = "Tempo"
        $value = $name
    }

    return [PSCustomObject]@{
        Type    = $type
        Name    = $display
        KeyName = $name
        Value   = $value
    }
}

# ------------------------------------------------------------
# 7. CHARACTER-STRING INPUT PARSER
#    Spaces, tabs and line breaks are ignored.
#    Longest keyword is matched first.
# ------------------------------------------------------------

function ConvertFrom-POPORInput {
    param(
        [Parameter(Mandatory = $true)]
        [string]$Text
    )

    if ([string]::IsNullOrWhiteSpace($Text)) {
        throw "입력값이 비어 있습니다."
    }

    $normalized = [regex]::Replace($Text, '\s+', '')
    $results = New-Object 'System.Collections.Generic.List[object]'
    $position = 0

    while ($position -lt $normalized.Length) {
        $matched = $null

        foreach ($word in $script:MatchKeywords) {
            if (($position + $word.Length) -gt $normalized.Length) {
                continue
            }

            $part = $normalized.Substring($position, $word.Length)

            if ($part -ceq $word) {
                $matched = $word
                break
            }
        }

        if ($null -eq $matched) {
            $invalidChar = $normalized.Substring($position, 1)
            throw "허용되지 않은 문자 또는 키워드: $invalidChar"
        }

        $results.Add((New-POPORItem -Text $matched))
        $position += $matched.Length
    }

    return ,$results.ToArray()
}

# ------------------------------------------------------------
# 8. ADD ITEMS AT CURSOR
# ------------------------------------------------------------

function Add-POPORItems {
    param([object[]]$NewItems)

    foreach ($item in $NewItems) {
        $script:Items.Insert($script:Cursor, $item)
        $script:Cursor++
    }

    Write-Host ""
    Write-Host "INPUT ACCEPTED: $($NewItems.Count)" -ForegroundColor Green
    Write-Host "CURSOR: $script:Cursor / ITEMS: $($script:Items.Count)"
}

# ------------------------------------------------------------
# 9. NEXT / PREVIOUS
# ------------------------------------------------------------

function Move-POPORNext {
    if ($script:Cursor -lt $script:Items.Count) {
        $script:Cursor++
    }
    Show-POPORStatus
}

function Move-POPORPrevious {
    if ($script:Cursor -gt 0) {
        $script:Cursor--
    }
    Show-POPORStatus
}

function Show-POPORStatus {
    Write-Host ""
    Write-Host "CURSOR: $script:Cursor / ITEMS: $($script:Items.Count)"
}

# ------------------------------------------------------------
# 10. SHOW INPUT LIST
# ------------------------------------------------------------

function Show-POPORLine {
    Write-Host ""
    Write-Host "========== X-LINE ==========" -ForegroundColor Cyan

    if ($script:Items.Count -eq 0) {
        Write-Host "등록된 입력값이 없습니다."
        return
    }

    for ($i = 0; $i -lt $script:Items.Count; $i++) {
        $item = $script:Items[$i]
        $marker = " "

        if ($i -eq $script:Cursor) {
            $marker = ">"
        }

        Write-Host (
            "{0} [{1}] {2,-12} {3,-12}" -f
            $marker, $i, $item.Name, $item.Type
        )
    }

    Write-Host "============================"
    Show-POPORStatus
}

# ------------------------------------------------------------
# 11. BUILD POWERHELL-NATIVE DOT SCORE MAP
#     Direct keyword lookup; no SHA/hash values are used.
#     Dot coordinates are stored as "x,y" strings to avoid
#     PowerShell nested-array enumeration/conversion problems.
# ------------------------------------------------------------

function New-POPORScoreKey {
    param(
        [string]$Name,
        [string]$Type,
        [int]$Row,
        [string]$Symbol,
        [string[]]$Dots
    )

    $script:ScoreKeyMap[$Name] = [PSCustomObject]@{
        Name   = $Name
        Type   = $Type
        Row    = $Row
        Symbol = $Symbol
        Dots   = @($Dots)
    }
}

function Initialize-POPORScoreKeys {
    $script:ScoreKeyMap = @{}

    $noteRows = @{
        "도" = 14; "레" = 13; "미" = 12; "파" = 11
        "솔" = 10; "라" = 9; "시" = 8
    }

    foreach ($name in $script:NoteNames) {
        New-POPORScoreKey -Name $name -Type "Note" -Row $noteRows[$name] -Symbol "●" -Dots @()
    }

    foreach ($name in $script:NoteNames) {
        New-POPORScoreKey -Name ($name + "샾") -Type "Sharp" -Row $noteRows[$name] -Symbol "●" -Dots @(
            "-1,0","0,0","1,0","-1,2","0,2","1,2",
            "0,-1","0,1","0,3"
        )
        New-POPORScoreKey -Name ($name + "플랫") -Type "Flat" -Row $noteRows[$name] -Symbol "●" -Dots @(
            "0,-2","0,-1","0,0","0,1","1,1","2,2","1,3","0,3"
        )
        New-POPORScoreKey -Name ($name + "쉼표") -Type "Rest" -Row 8 -Symbol "·" -Dots @()
    }

    # Treble clef: PowerShell-native coordinate list.
    $trebleDots = @(
        "0,0","1,1","2,2","3,3","4,4","5,5","5,6","4,7",
        "3,8","2,9","1,10","0,11","-1,10","-2,9","-2,8",
        "-1,7","0,6","1,5","2,4","3,5","4,6","4,7",
        "3,8","2,8","1,7","0,6"
    )

    # Bass clef and two F-position dots.
    $bassDots = @(
        "0,3","1,2","2,1","3,1","4,2","5,3","5,4","4,5",
        "3,6","2,7","1,7","0,6","-1,5","-1,4","0,4",
        "1,5","2,6","3,5","6,3","8,3","6,6","8,6"
    )

    New-POPORScoreKey -Name "높은음자리표" -Type "TrebleClef" -Row 5 -Symbol "" -Dots $trebleDots
    New-POPORScoreKey -Name "낮은음자리표" -Type "BassClef" -Row 5 -Symbol "" -Dots $bassDots
    New-POPORScoreKey -Name "도돌임표" -Type "Repeat" -Row 5 -Symbol "↻" -Dots @()
    New-POPORScoreKey -Name "마침표" -Type "End" -Row 5 -Symbol "●" -Dots @()
    New-POPORScoreKey -Name "간주" -Type "Section" -Row 5 -Symbol "◇" -Dots @()
    New-POPORScoreKey -Name "중주" -Type "Section" -Row 5 -Symbol "◆" -Dots @()
    New-POPORScoreKey -Name "반주" -Type "Section" -Row 5 -Symbol "○" -Dots @()
    New-POPORScoreKey -Name "빠르게" -Type "Tempo" -Row 2 -Symbol "»" -Dots @()
    New-POPORScoreKey -Name "느리게" -Type "Tempo" -Row 2 -Symbol "«" -Dots @()
    New-POPORScoreKey -Name "더빠르게" -Type "Tempo" -Row 2 -Symbol "≫" -Dots @()
    New-POPORScoreKey -Name "더느리게" -Type "Tempo" -Row 2 -Symbol "≪" -Dots @()
}

# ------------------------------------------------------------
# 12. DRAW DOT PATTERN ON CANVAS
# ------------------------------------------------------------

function Set-POPORDotPattern {
    param(
        [object[]]$Canvas,
        [int]$CenterX,
        [int]$CenterY,
        [string[]]$Dots,
        [int]$Width,
        [int]$Height
    )

    foreach ($point in $Dots) {
        $xy = $point.Split(',')
        if ($xy.Count -ne 2) { continue }

        $x = $CenterX + [int]$xy[0]
        $y = $CenterY + [int]$xy[1]

        if ($x -ge 0 -and $x -lt $Width -and
            $y -ge 0 -and $y -lt $Height) {
            $Canvas[$y][$x] = [char]0x00B7
        }
    }
}

# ------------------------------------------------------------
# 13. RUN - HASH-KEYED HORIZONTAL DOT SCORE
# ------------------------------------------------------------

function Show-POPORRun {
    Write-Host ""
    Write-Host "========== POPOR SCORE ==========" -ForegroundColor Cyan

    if ($script:Stopped) {
        Write-Host "정지 상태를 해제하고 RUN을 재개합니다." -ForegroundColor Yellow
        $script:Stopped = $false
    }

    if ($script:Items.Count -eq 0) {
        Write-Host "악보에 표시할 입력값이 없습니다."
        return
    }

    Initialize-POPORScoreKeys

    $beatsPerMeasure = 4
    $measuresPerLine = 4
    $noteGap = 9
    $height = 18
    $staffRows = @(4, 6, 8, 10, 12)

    $scoreData = New-Object 'System.Collections.Generic.List[object]'
    $totalItems = $script:Items.Count

    for ($i = 0; $i -lt $totalItems; $i++) {
        $item = $script:Items[$i]
        $name = [string]$item.KeyName

        Write-Progress -Activity "POPOR DOT PATTERN BUILD" `
            -Status "$($i + 1) / $totalItems : $($item.Name)" `
            -PercentComplete ([int](($i + 1) * 100 / $totalItems))

        if (-not $script:ScoreKeyMap.ContainsKey($name)) {
            Write-Host "PATTERN NOT FOUND: $($item.Name)" -ForegroundColor Yellow
            continue
        }

        $keyData = $script:ScoreKeyMap[$name]
        $scoreData.Add([PSCustomObject]@{
            Name   = $item.Name
            KeyName = $keyData.Name
            Type   = $keyData.Type
            Row    = $keyData.Row
            Symbol = $keyData.Symbol
            Dots   = @($keyData.Dots)
        })
    }

    Write-Progress -Activity "POPOR DOT PATTERN BUILD" -Completed

    if ($scoreData.Count -eq 0) {
        Write-Host "악보에 표시할 입력값이 없습니다."
        return
    }

    $notesPerLine = $beatsPerMeasure * $measuresPerLine
    $totalLines = [math]::Ceiling($scoreData.Count / $notesPerLine)

    Write-Host "TIME: 4/4"
    Write-Host "ITEMS: $($scoreData.Count)"
    Write-Host "MEASURES: $([math]::Ceiling($scoreData.Count / $beatsPerMeasure))"
    Write-Host "DOT MODE: POWERSHELL COORDINATE ALGORITHM"
    Write-Host ""

    for ($lineIndex = 0; $lineIndex -lt $totalLines; $lineIndex++) {
        $startIndex = $lineIndex * $notesPerLine
        $endIndex = [math]::Min($startIndex + $notesPerLine, $scoreData.Count)
        $lineCount = $endIndex - $startIndex
        $width = ($lineCount * $noteGap) + 12

        $canvas = New-Object 'System.Collections.Generic.List[object]'
        for ($r = 0; $r -lt $height; $r++) {
            $row = New-Object 'System.Char[]' $width
            for ($c = 0; $c -lt $width; $c++) {
                $row[$c] = [char]0x20
            }
            $canvas.Add($row)
        }

        foreach ($staffRow in $staffRows) {
            for ($x = 0; $x -lt $width; $x++) {
                $canvas[$staffRow][$x] = [char]0x2500
            }
        }

        for ($i = 0; $i -lt $lineCount; $i++) {
            $entry = $scoreData[$startIndex + $i]
            $x = 6 + ($i * $noteGap)
            $y = [int]$entry.Row

            switch ($entry.Type) {
                "Note" {
                    if ($y -ge 0 -and $y -lt $height) {
                        $canvas[$y][$x] = [char]0x25CF
                    }
                    if ($entry.KeyName -eq "도") {
                        $canvas[14][$x - 1] = [char]0x2500
                        $canvas[14][$x] = [char]0x25CF
                        $canvas[14][$x + 1] = [char]0x2500
                    }
                }
                "Sharp" {
                    Set-POPORDotPattern -Canvas $canvas.ToArray() -CenterX ($x - 1) -CenterY ($y - 2) -Dots $entry.Dots -Width $width -Height $height
                    $canvas[$y][$x] = [char]0x25CF
                }
                "Flat" {
                    Set-POPORDotPattern -Canvas $canvas.ToArray() -CenterX ($x - 1) -CenterY ($y - 2) -Dots $entry.Dots -Width $width -Height $height
                    $canvas[$y][$x] = [char]0x25CF
                }
                "Rest" {
                    $canvas[$y][$x] = [char]0x00B7
                }
                "TrebleClef" {
                    Set-POPORDotPattern -Canvas $canvas.ToArray() -CenterX $x -CenterY 1 -Dots $entry.Dots -Width $width -Height $height
                }
                "BassClef" {
                    Set-POPORDotPattern -Canvas $canvas.ToArray() -CenterX $x -CenterY 2 -Dots $entry.Dots -Width $width -Height $height
                }
                default {
                    if (-not [string]::IsNullOrEmpty($entry.Symbol)) {
                        $canvas[$y][$x] = [char]$entry.Symbol[0]
                    }
                }
            }
        }

        for ($i = 0; $i -lt $lineCount; $i++) {
            if ((($i + 1) % $beatsPerMeasure) -eq 0) {
                $barX = 6 + (($i + 1) * $noteGap) - 4
                if ($barX -lt $width) {
                    for ($r = 4; $r -le 12; $r++) {
                        $canvas[$r][$barX] = [char]0x2502
                    }
                }
            }
        }

        Write-Host ("STAFF LINE {0} / {1}" -f ($lineIndex + 1), $totalLines) -ForegroundColor Cyan
        for ($r = 0; $r -lt $height; $r++) {
            $output = -join $canvas[$r]
            switch ($r) {
                4  { Write-Host "F5 | $output" }
                6  { Write-Host "D5 | $output" }
                8  { Write-Host "B4 | $output" }
                10 { Write-Host "G4 | $output" }
                12 { Write-Host "E4 | $output" }
                default { Write-Host "   | $output" }
            }
        }

        $labels = for ($i = 0; $i -lt $lineCount; $i++) {
            $scoreData[$startIndex + $i].Name
        }
        Write-Host ("ITEMS: " + ($labels -join " | "))
        Write-Host ""
    }

    Write-Host "================================="
    Write-Host "POPOR SCORE COMPLETE" -ForegroundColor Green
}

# ------------------------------------------------------------
# 14. SAVE
# ------------------------------------------------------------

function Save-POPOR {
    param([string]$Path = $ProjectFile)

    if ([string]::IsNullOrWhiteSpace($Path)) {
        throw "저장 경로가 비어 있습니다."
    }

    $parent = Split-Path -Parent $Path

    if (-not [string]::IsNullOrWhiteSpace($parent)) {
        if (-not (Test-Path -LiteralPath $parent)) {
            New-Item -ItemType Directory -Path $parent -Force | Out-Null
        }
    }

    $data = [PSCustomObject]@{
        Version = $script:Version
        Cursor  = $script:Cursor
        Items   = @($script:Items.ToArray())
        SavedAt = (Get-Date).ToString("yyyy-MM-dd HH:mm:ss")
    }

    $json = $data | ConvertTo-Json -Depth 8

    [System.IO.File]::WriteAllText(
        $Path,
        $json,
        (New-Object System.Text.UTF8Encoding($true))
    )

    Write-Host ""
    Write-Host "SAVED: $Path" -ForegroundColor Green
}
# ------------------------------------------------------------
# 14-1. CONVERT JSON DATA TO HTML
# ------------------------------------------------------------

function ConvertTo-POPORHtml {
    param(
        [Parameter(Mandatory = $true)]
        [object]$Data,

        [string]$Title = "POPOR 악보"
    )

    $json = $Data | ConvertTo-Json -Depth 8
    $jsonForScript = $json -replace '</', '<\/'
    $titleForHtml = [System.Net.WebUtility]::HtmlEncode($Title)

    $template = @'
<!doctype html>
<html lang="ko">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>__TITLE__</title>
  <script src="https://cdnjs.cloudflare.com/ajax/libs/abcjs/6.2.3/abcjs-basic-min.js"></script>
  <style>
    body { font-family: sans-serif; margin: 24px; }
    textarea { box-sizing: border-box; width: 100%; font: 14px/1.4 Consolas, "Courier New", monospace; }
    #xml { height: 300px; }
    #score { overflow-x: auto; margin-top: 20px; padding: 16px; border: 1px solid #ccc; background: #fff; }
    button { margin-top: 10px; padding: 8px 16px; cursor: pointer; }
    #message { color: #b00020; white-space: pre-wrap; }
  </style>
</head>
<body>
  <h2>__TITLE__</h2>
  <p>JSON을 수정한 뒤 <b>악보 그리기</b>를 누르세요.</p>
  <textarea id="xml" placeholder="여기에 JSON을 붙여 넣으세요."></textarea>
  <br>
  <button id="drawButton">악보 그리기</button>
  <p id="message"></p>
  <div id="score"></div>

  <script type="application/json" id="popor-data">__JSON__</script>

  <script>
    (function () {
      var newline = String.fromCharCode(10);
      var xmlBox = document.getElementById("xml");
      var scoreBox = document.getElementById("score");
      var messageBox = document.getElementById("message");
      var dataScript = document.getElementById("popor-data");

      try {
        var embedded = JSON.parse(dataScript.textContent);
        xmlBox.value = JSON.stringify(embedded, null, 2);
      } catch (e) {
        xmlBox.value = dataScript.textContent;
      }

      function draw() {
        messageBox.textContent = "";
        scoreBox.innerHTML = "";

        var input = xmlBox.value.trim();
        if (!input) {
          messageBox.textContent = "내용을 입력하세요.";
          return;
        }

        try {
          if (typeof ABCJS === "undefined") {
            throw new Error("악보 라이브러리를 불러오지 못했습니다. 인터넷 연결을 확인해 주세요.");
          }

          var abc;
          if (input.charAt(0) === "{" || input.charAt(0) === "[") {
            abc = jsonToAbc(input);
          } else {
            throw new Error("JSON만 지원합니다. 입력값이 { 또는 [ 로 시작해야 합니다.");
          }

          ABCJS.renderAbc("score", abc, {
            responsive: "resize",
            staffwidth: 800,
            scale: 1.2
          });
        } catch (error) {
          messageBox.textContent = "오류: " + error.message;
        }
      }

      function jsonToAbc(jsonText) {
        var data = JSON.parse(jsonText);
        var items = data.Items || data.items || [];
        if (!Array.isArray(items) || items.length === 0) {
          throw new Error("JSON에서 Items 배열을 찾지 못했습니다.");
        }

        var abc = "X:1" + newline +
                  "T:계이름 악보" + newline +
                  "M:4/4" + newline +
                  "L:1/4" + newline +
                  "K:C" + newline;

        var notes = [];
        for (var i = 0; i < items.length; i++) {
          var item = items[i];
          if (item.Type === "Note" || item.type === "Note") {
            var value = item.Value || item.value;
            if (value) {
              notes.push(value);
            }
          }
        }

        if (notes.length === 0) {
          throw new Error("연주할 음표를 찾지 못했습니다.");
        }

        var line = "";
        for (var i = 0; i < notes.length; i++) {
          line += notes[i] + " ";
          if ((i + 1) % 4 === 0) {
            line += "| ";
          }
        }
        if (notes.length % 4 !== 0) {
          line += "|";
        }

        abc += line;
        return abc;
      }

      document.getElementById("drawButton").addEventListener("click", draw);
      window.addEventListener("load", draw);
    }());
  </script>
</body>
</html>
'@

    $html = $template.Replace('__TITLE__', $titleForHtml).Replace('__JSON__', $jsonForScript)
    return $html
}

# ------------------------------------------------------------
# 14-2. EXPORT CURRENT ITEMS TO HTML
# ------------------------------------------------------------

function Export-POPORHtml {
    param(
        [string]$Path = (Join-Path (Split-Path -Parent $ProjectFile) "POPOR.html")
    )

    if ([string]::IsNullOrWhiteSpace($Path)) {
        throw "HTML 저장 경로가 비어 있습니다."
    }

    $parent = Split-Path -Parent $Path
    if (-not [string]::IsNullOrWhiteSpace($parent)) {
        if (-not (Test-Path -LiteralPath $parent)) {
            New-Item -ItemType Directory -Path $parent -Force | Out-Null
        }
    }

    $data = [PSCustomObject]@{
        Version = $script:Version
        Cursor  = $script:Cursor
        Items   = @($script:Items.ToArray())
        SavedAt = (Get-Date).ToString("yyyy-MM-dd HH:mm:ss")
    }

    $html = ConvertTo-POPORHtml -Data $data -Title "POPOR 0.1 악보"

    [System.IO.File]::WriteAllText(
        $Path,
        $html,
        (New-Object System.Text.UTF8Encoding($true))
    )

    Write-Host ""
    Write-Host "HTML SAVED: $Path" -ForegroundColor Green
}
# ------------------------------------------------------------
# 15. RESTORE
# ------------------------------------------------------------

function Restore-POPOR {
    if (-not (Test-Path -LiteralPath $ProjectFile)) {
        return
    }

    try {
        $json = [System.IO.File]::ReadAllText(
            $ProjectFile,
            [System.Text.Encoding]::UTF8
        )

        $data = $json | ConvertFrom-Json
        $script:Items.Clear()

        foreach ($savedItem in @($data.Items)) {
            if ($null -eq $savedItem) {
                continue
            }

            $name = [string]$savedItem.KeyName

            if ([string]::IsNullOrWhiteSpace($name)) {
                $name = ([string]$savedItem.Name).Replace(" ", "")
            }

            if (-not $script:KeywordTable.ContainsKey($name)) {
                throw "저장 파일에 등록되지 않은 키워드가 있습니다: $name"
            }

            $script:Items.Add((New-POPORItem -Text $name))
        }

        $script:Cursor = [int]$data.Cursor
        $script:Cursor = [math]::Max(0, [math]::Min($script:Cursor, $script:Items.Count))

        Write-Host "RESTORE COMPLETE" -ForegroundColor Green
    }
    catch {
        $script:Items.Clear()
        $script:Cursor = 0
        Write-Host "RESTORE ERROR: $($_.Exception.Message)" -ForegroundColor Red
    }
}

# ------------------------------------------------------------
# 16. WINDOW / SCREEN
# ------------------------------------------------------------

function Show-POPORWindow {
    $Host.UI.RawUI.WindowTitle = "POPOR 0.1"
    Clear-Host
    Show-POPORScreen
}

# ------------------------------------------------------------
# 17. MAIN SCREEN
# ------------------------------------------------------------

function Show-POPORScreen {
    Write-Host "goal?= | title(T)= POPOR 0.1"
    Write-Host ""
    Write-Host "도 | 레 | 미 | 파 | 솔 | 라 | 시 | 도 |"
    Write-Host "도샾 | 레샾 | 미샾 | 파샾 | 솔샾 | 라샾 | 시샾"
    Write-Host "도플랫 | 레플랫 | 미플랫 | 파플랫 | 솔플랫 | 라플랫 | 시플랫"
    Write-Host "도쉼표 | 레쉼표 | 미쉼표 | 파쉼표 | 솔쉼표 | 라쉼표 | 시쉼표"
    Write-Host "도돌임표 | 마침표 | 높은음자리표 | 낮은음자리표"
    Write-Host "간주 | 중주 | 반주"
    Write-Host "빠르게 | 느리게 | 더 빠르게 | 더 느리게"
    Write-Host ""
    Write-Host "PS:"
    Write-Host "NXT='0' | PRE='00' | SAVE='A:/ingOO/DATE-T-.POR'"
    Write-Host "RUN | X-LINE | [STOP] | WINDOW | HTML | EXIT"
    Write-Host "SAVEHTML='A:/ingOO/POPOR.html'"
    Write-Host "----------------------------------------"
    Show-POPORStatus
}

# ------------------------------------------------------------
# 18. INPUT HELP
# ------------------------------------------------------------

function Show-POPORHelp {
    Write-Host ""
    Write-Host "입력 방법:"
    Write-Host "  도 레 미 파 솔"
    Write-Host "  도레미파솔"
    Write-Host "  도도라라파파"
    Write-Host "  도샾 레플랫 도쉼표"
    Write-Host "  더 빠르게"
    Write-Host ""
    Write-Host "숫자나 등록되지 않은 문자는 입력할 수 없습니다."
    Write-Host "화면에 표시된 키워드만 입력하이소."
    Write-Host "  HTML"
    Write-Host "  SAVEHTML='A:/ingOO/POPOR.html'"
}

# ------------------------------------------------------------
# 19. MAIN LOOP
# ------------------------------------------------------------

Restore-POPOR
Show-POPORScreen
Show-POPORHelp

while ($true) {
    $inputText = Read-Host "POPOR INPUT"

    if ($null -eq $inputText) {
        continue
    }

    $command = $inputText.Trim()

    if ([string]::IsNullOrWhiteSpace($command)) {
        Write-Host "입력값이 비어 있습니다. 음표 키워드를 입력하이소." -ForegroundColor Yellow
        continue
    }

    # EXIT
    if ($command -ieq "EXIT") {
        try {
            Save-POPOR
        }
        catch {
            Write-Host "SAVE ERROR: $($_.Exception.Message)" -ForegroundColor Red
        }

        Write-Host "POPOR EXIT"
        break
    }

    # RUN
    if ($command -ieq "RUN") {
        Show-POPORRun
        continue
    }

    # X-LINE
    if ($command -ieq "X-LINE") {
        Show-POPORLine
        continue
    }

    # STOP
    if ($command -ieq "[STOP]") {
        $script:Stopped = $true
        Write-Host "POPOR STOPPED - RUN이 정지되었습니다." -ForegroundColor Yellow
        continue
    }

    # WINDOW
    if ($command -ieq "WINDOW") {
        Show-POPORWindow
        continue
    }

    # NEXT
    if ($command -match "^NXT\s*=\s*['""]0['""]$") {
        Move-POPORNext
        continue
    }

    # PREVIOUS
    if ($command -match "^PRE\s*=\s*['""]00['""]$") {
        Move-POPORPrevious
        continue
    }

    # SAVE
    if ($command -match "^SAVE\s*=\s*(['""])(.+)\1$") {
        $savePath = $Matches[2].Replace("/", "\")

        try {
            Save-POPOR -Path $savePath
        }
        catch {
            Write-Host "SAVE ERROR: $($_.Exception.Message)" -ForegroundColor Red
        }

        continue
    }
        # HTML (기본 경로: A:\ingOO\POPOR.html)
    if ($command -ieq "HTML") {
        try {
            $htmlPath = [System.IO.Path]::ChangeExtension($ProjectFile, ".html")
            Export-POPORHtml -Path $htmlPath
        }
        catch {
            Write-Host "HTML ERROR: $($_.Exception.Message)" -ForegroundColor Red
        }
        continue
    }

    # SAVEHTML='A:/ingOO/POPOR.html'
    if ($command -match "^SAVEHTML\s*=\s*(['""])(.+)\1$") {
        $htmlPath = $Matches[2].Replace("/", "\")

        try {
            Export-POPORHtml -Path $htmlPath
        }
        catch {
            Write-Host "HTML ERROR: $($_.Exception.Message)" -ForegroundColor Red
        }

        continue
    }

    # MUSIC KEYWORD INPUT
    try {
        $parsedItems = ConvertFrom-POPORInput -Text $command

        if ($parsedItems.Count -gt 0) {
            Add-POPORItems -NewItems $parsedItems
        }
    }
    catch {
        Write-Host ""
        Write-Host "INPUT ERROR: $($_.Exception.Message)" -ForegroundColor Red
        Write-Host "허용 입력 예시: 도 레 미 파 솔"
        Write-Host "붙여쓰기 예시: 도레미파솔"
        Write-Host "명령어: RUN | X-LINE | [STOP] | WINDOW | EXIT"
        Write-Host ""
    }
}
