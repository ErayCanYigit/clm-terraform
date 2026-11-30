<#
Builds a BigFix CLM "Import Service" ZIP for one folder of this repo.

It starts from a ZIP exported from a working Git-Terraform catalog
(Publish > Services > Action > Export Service Catalog) and changes:
  - the Git folder the workflow runs,
  - the request form: one field per variable in the folder's variables.tf,
    a drop-down list when the variable has a contains([...], var.x) validation,
    otherwise a text box; the Terraform default becomes the field default,
  - the form, workflow, catalog and service names.

Usage:
  .\tools\New-ClmCatalog.ps1 -Folder gcp-network-storage -ServiceName "GCP Network Storage Plus" `
      -TemplateZip C:\path\GCP_Virtual_Machine.zip -OutDir C:\path\out
#>
param(
    [Parameter(Mandatory = $true)] [string] $Folder,
    [Parameter(Mandatory = $true)] [string] $ServiceName,
    [Parameter(Mandatory = $true)] [string] $TemplateZip,
    [string] $BaseName = "",
    [string] $FormName = "",
    [string] $WorkflowName = "",
    [string] $Description = "",
    [string] $ShortDescription = "",
    [string] $RepoDir = (Split-Path -Parent $PSScriptRoot),
    [string] $OutDir = (Get-Location).Path
)

$ErrorActionPreference = "Stop"
Add-Type -AssemblyName System.IO.Compression
Add-Type -AssemblyName System.IO.Compression.FileSystem

# Variables CLM fills in itself; they never appear on the form.
$clmVariables = @("gcp_projectid", "project", "path", "googleregion", "gcp_type",
                  "gcp_client_email", "gcp_private_key_id", "gcp_private_key")

if ($BaseName -eq "") { $BaseName = ($ServiceName -replace "[^A-Za-z0-9]", "") }
if ($Description -eq "") { $Description = $ServiceName }
if ($ShortDescription -eq "") { $ShortDescription = $ServiceName }
# Pass FormName/WorkflowName to overwrite a catalog whose names do not follow this pattern.
$formName = if ($FormName -ne "") { $FormName } else { "${BaseName}Form" }
$workflowName = if ($WorkflowName -ne "") { $WorkflowName } else { "${BaseName}Workflow" }

# ---------- read the variables of the folder ----------
$varFile = Join-Path (Join-Path $RepoDir $Folder) "variables.tf"
if (-not (Test-Path $varFile)) { throw "variables.tf not found: $varFile" }
$hcl = [IO.File]::ReadAllText($varFile)

function Get-Block([string] $text, [int] $openBrace) {
    $depth = 0
    for ($i = $openBrace; $i -lt $text.Length; $i++) {
        if ($text[$i] -eq '{') { $depth++ }
        elseif ($text[$i] -eq '}') { $depth--; if ($depth -eq 0) { return $text.Substring($openBrace, $i - $openBrace + 1) } }
    }
    throw "Unclosed block"
}

$vars = @()
foreach ($m in [regex]::Matches($hcl, 'variable\s+"([A-Za-z0-9_]+)"\s*\{')) {
    $name = $m.Groups[1].Value
    if ($clmVariables -contains $name) { continue }
    $block = Get-Block $hcl ($m.Index + $m.Length - 1)

    $desc = ""
    $d = [regex]::Match($block, 'description\s*=\s*"([^"]*)"')
    if ($d.Success) { $desc = $d.Groups[1].Value }

    $default = ""
    $df = [regex]::Match($block, '(?m)^\s*default\s*=\s*(?:"([^"]*)"|([^\s#]+))')
    if ($df.Success) { $default = if ($df.Groups[1].Success) { $df.Groups[1].Value } else { $df.Groups[2].Value } }

    $allowed = @()
    $al = [regex]::Match($block, 'contains\(\s*\[([^\]]*)\]\s*,\s*var\.' + $name + '\s*\)')
    if ($al.Success) {
        $allowed = @($al.Groups[1].Value.Split(",") | ForEach-Object { $_.Trim().Trim('"') } | Where-Object { $_ -ne "" })
    }

    # Label: the description up to the first ":" or " (".
    $label = $name -replace "_", " "
    if ($desc -ne "") { $label = ($desc -split ":| \(")[0].Trim() }

    $vars += [pscustomobject]@{ Name = $name; Label = $label; Tooltip = $(if ($desc) { $desc } else { $label });
                                Default = $default; Allowed = $allowed }
}
if ($vars.Count -eq 0) { throw "No form variables found in $varFile" }

# ---------- read the template ZIP ----------
function Read-ZipJson([IO.Compression.ZipArchive] $zip, [string] $entry) {
    $e = $zip.GetEntry($entry)
    if ($null -eq $e) { throw "Template ZIP has no $entry" }
    $r = New-Object IO.StreamReader($e.Open(), [Text.Encoding]::UTF8)
    try { return $r.ReadToEnd() } finally { $r.Close() }
}

$src = [IO.Compression.ZipFile]::OpenRead((Resolve-Path $TemplateZip).Path)
$texts = @{}
try { foreach ($e in $src.Entries) { if ($e.Name -ne "" -and $e.Name -ne ".json") { $texts[$e.FullName] = Read-ZipJson $src $e.FullName } } }
finally { $src.Dispose() }

function Copy-Object($o) { return ($o | ConvertTo-Json -Depth 50 -Compress | ConvertFrom-Json) }

# ---------- form ----------
$ui = $texts["ManageUITemplate.json"] | ConvertFrom-Json
$tab = $ui.TemplateJson.Tabs[0]
$protoText = $tab.Controls | Where-Object { $_.ControlType -eq "textbox" } | Select-Object -First 1
$protoSelect = $tab.Controls | Where-Object { $_.ControlType -eq "select" } | Select-Object -First 1
if ($null -eq $protoText -or $null -eq $protoSelect) { throw "The template form needs at least one textbox and one select control" }

$rand = New-Object Random
$controls = @()
$seq = 1
foreach ($v in $vars) {
    if ($v.Allowed.Count -gt 0) {
        $c = Copy-Object $protoSelect
        $c."Allowed Values" = ($v.Allowed -join ",")
        $c."Bind Data Source" = "StringArray"
        $c.Validators = @()
        $def = $v.Default
        if ($v.Allowed -notcontains $def) { $def = $v.Allowed[0] }
        $c."Default Value" = $def
    }
    else {
        $c = Copy-Object $protoText
        $c.Validators = @("Required")
        $c."Default Value" = $v.Default
    }
    $c.uniqueId = "tf_" + $v.Name
    $c."Display Name" = $v.Label
    $c.Tooltip = $v.Tooltip
    $c.Visibility = "true"
    $c.Validation = "true"
    $c."Validation Message" = "$($v.Label) is required."
    $c.ControlId = [string]$rand.Next(100000000, 2000000000)
    $c.Seq = $seq
    $controls += $c
    $seq++
}
$tab.Controls = $controls
$ui.TemplateName = $formName
$ui.TemplateDescription = $formName
$ui.UITemplateName = "$formName ( Version 1)"
$ui.Version = 1

# ---------- workflow ----------
$wf = $texts["ManageProcessTemplate.json"] | ConvertFrom-Json
$wf.TemplateName = $workflowName
$wf.TemplateDescription = $workflowName
$gitParam = $null
foreach ($t in $wf.Tasks) { foreach ($p in $t.TemplateTaskParam) { if ($p.ParamName -eq "GitTerraformVariable") { $gitParam = $p } } }
if ($null -eq $gitParam) { throw "The template workflow has no GitTerraformVariable parameter" }

$kv = @($gitParam.TaskBPKeyValueParam)
$fixed = @($kv | Where-Object { $_.isUIField -ne "Y" })
$protoKv = $kv | Where-Object { $_.isUIField -eq "Y" } | Select-Object -First 1
$tfvars = $fixed | Where-Object { $_.KeyName -eq "tfvariables" }
$folderKv = $fixed | Where-Object { $_.KeyName -eq "gittfsourcefolder" }
if ($null -eq $protoKv -or $null -eq $tfvars -or $null -eq $folderKv) { throw "Unexpected GitTerraformVariable layout in the template" }
$folderKv.KeyValue = $Folder
$folderKv.ActualKeyValue = $Folder

$next = [int]$tfvars.Index + 1
$newKv = @()
foreach ($v in $vars) {
    $k = Copy-Object $protoKv
    $k.KeyName = $v.Name
    $k.KeyValue = "tf_" + $v.Name
    $k.ActualKeyValue = "tf_" + $v.Name
    $k.Rank = $next
    $k.Index = $next
    $k.ParentIndex = [int]$tfvars.Index
    $newKv += $k
    $next++
}
$gitParam.TaskBPKeyValueParam = @($fixed + $newKv)

# ---------- catalog and service ----------
$cat = $texts["ManageCatalog.json"] | ConvertFrom-Json
$cat.CatalogNameInEnglish = $BaseName
$cat.Description = $BaseName

$pub = $texts["PublishServiceCatalog.json"] | ConvertFrom-Json
$pub.CatalogName = $BaseName
$pub.ServiceCatalogName = $ServiceName
$pub.ServiceCatalogDescription = $Description
$pub.ServiceCatalogShortDescription = $ShortDescription
$pub.TemplateName = $workflowName

$texts["ManageUITemplate.json"] = ConvertTo-Json -InputObject $ui -Depth 50 -Compress
$texts["ManageProcessTemplate.json"] = ConvertTo-Json -InputObject $wf -Depth 50 -Compress
$texts["ManageCatalog.json"] = ConvertTo-Json -InputObject $cat -Depth 50 -Compress
$texts["PublishServiceCatalog.json"] = ConvertTo-Json -InputObject $pub -Depth 50 -Compress

# ---------- write the ZIP (forward-slash entry names, UTF-8 without BOM) ----------
New-Item -ItemType Directory -Force -Path $OutDir | Out-Null
$outZip = Join-Path $OutDir "$BaseName.zip"
if (Test-Path $outZip) { Remove-Item $outZip -Force }
$utf8 = New-Object Text.UTF8Encoding($false)
$zip = [IO.Compression.ZipFile]::Open($outZip, [IO.Compression.ZipArchiveMode]::Create)
try {
    foreach ($name in $texts.Keys) {
        $w = New-Object IO.StreamWriter($zip.CreateEntry($name).Open(), $utf8)
        try { $w.Write($texts[$name]) } finally { $w.Close() }
    }
    $zip.CreateEntry("CustomTables/.json") | Out-Null
}
finally { $zip.Dispose() }

Write-Output "ZIP: $outZip"
Write-Output "Service: $ServiceName | catalog $BaseName | form $formName | workflow $workflowName | folder $Folder"
foreach ($v in $vars) {
    $kind = if ($v.Allowed.Count -gt 0) { "list: " + ($v.Allowed -join ", ") } else { "text" }
    Write-Output ("  {0,-14} default '{1}'  ({2})" -f $v.Name, $v.Default, $kind)
}
