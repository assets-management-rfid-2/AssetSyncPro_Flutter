param (
    [Parameter(Mandatory=$true)]
    [string]$FolderPath,

    [switch]$ShowFiles
)

# Function to check if a command exists
function Test-Command($CommandName) {
    return $null -ne (Get-Command $CommandName -ErrorAction SilentlyContinue)
}

# Check if the folder exists
if (-not (Test-Path $FolderPath -PathType Container)) {
    Write-Error "The specified folder does not exist: $FolderPath"
    exit 1
}

# Use the built-in tree command if available
if (Test-Command "tree") {
    $treeArgs = "/F"
    if (-not $ShowFiles) {
        $treeArgs = "/A"
    }

    tree $FolderPath $treeArgs
}
else {
    # If tree command is not available, use Get-ChildItem as an alternative
    $indent = 0
    $indentString = "    "

    function Show-Tree($path) {
        $items = Get-ChildItem $path

        foreach ($item in $items) {
            Write-Host ($indentString * $indent + "|--" + $item.Name)

            if ($item.PSIsContainer) {
                $indent++
                Show-Tree $item.FullName
                $indent--
            }
        }
    }

    Write-Host $FolderPath
    Show-Tree $FolderPath
}