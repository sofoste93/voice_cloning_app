param(
    [string]$Compiler = 'ISCC.exe',
    [string]$Python = '.venv-neptune\Scripts\python.exe'
)

$ErrorActionPreference = 'Stop'
Push-Location (Split-Path -Parent $PSScriptRoot)
try {
    $version = & $Python -c 'from src import __version__; print(__version__)'
    if ($LASTEXITCODE -ne 0 -or $version -notmatch '^\d+\.\d+\.\d+$') {
        throw 'Could not read the Neptune version.'
    }

    New-Item -ItemType Directory -Force dist/tools | Out-Null
    $archive = 'dist/tools/python-embed.zip'
    if (-not (Test-Path -LiteralPath $archive)) {
        Invoke-WebRequest -UseBasicParsing 'https://www.python.org/ftp/python/3.11.9/python-3.11.9-embed-amd64.zip' -OutFile $archive
    }
    if ((Get-FileHash -LiteralPath $archive).Hash -ne '009D6BF7E3B2DDCA3D784FA09F90FE54336D5B60F0E0F305C37F400BF83CFD3B') {
        throw 'Embedded Python ZIP checksum mismatch.'
    }

    $stage = Join-Path (Resolve-Path dist) ([guid]::NewGuid().ToString('N'))
    New-Item -ItemType Directory -Path $stage | Out-Null
    $payload = Join-Path $stage 'payload'
    Expand-Archive -LiteralPath $archive -DestinationPath $payload
    $pipWheel = 'pip-26.0.1-py3-none-any.whl'
    if (-not (Test-Path "dist/tools/$pipWheel")) {
        & $Python -m pip download --only-binary=:all: --no-deps pip==26.0.1 -d dist/tools
        if ($LASTEXITCODE -ne 0) { throw 'Could not download pip.' }
    }
    if ((Get-FileHash "dist/tools/$pipWheel").Hash -ne 'BDB1B08F4274833D62C1AA29E20907365A2CEB950410DF15FC9521BAD440122B') {
        throw 'pip checksum mismatch.'
    }
    $docopt = 'dist/tools/docopt-0.6.2.tar.gz'
    if (-not (Test-Path $docopt)) {
        Invoke-WebRequest -UseBasicParsing 'https://files.pythonhosted.org/packages/a2/55/8f8cab2afd404cf578136ef2cc5dfb50baa1761b68c9da1fb1e4eed343c9/docopt-0.6.2.tar.gz' -OutFile $docopt
    }
    if ((Get-FileHash $docopt).Hash -ne '49b3a825280bd66b3aa83585ef59c4a8c82f2c8a522dbe754a8bc8d08c85c491') {
        throw 'docopt checksum mismatch.'
    }
    & $Python -m pip wheel --no-deps --no-cache-dir $docopt -w $stage
    if ($LASTEXITCODE -ne 0) { throw 'Could not build docopt.' }
    Copy-Item -Path "dist/tools/$pipWheel", "$stage/docopt-0.6.2-py2.py3-none-any.whl" -Destination $payload
    Copy-Item -Path packaging/install_dependencies.py, packaging/requirements-windows.txt -Destination $payload
    @('python311.zip', '.', 'Lib\site-packages', $pipWheel, 'import site') |
        Set-Content -Encoding ascii "$payload/python311._pth"

    & $Compiler "/DVersion=$version" "/DPayload=$payload" packaging/neptune.iss
    if ($LASTEXITCODE -ne 0) { throw 'Inno Setup compilation failed.' }

    $file = Get-Item "dist/Neptune-$version-Windows-x64-Setup.exe"
    $sha = (Get-FileHash -LiteralPath $file.FullName).Hash.ToLowerInvariant()
    "$sha  $($file.Name)" | Set-Content -Encoding ascii "dist/$($file.BaseName).sha256"
    $file
}
finally {
    Pop-Location
}
