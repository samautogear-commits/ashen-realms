param([string[]]$What = @('World','Tex','Snd'))
$here = Split-Path -Parent $MyInvocation.MyCommand.Path; $out = (Resolve-Path "$here\..\game").Path
foreach ($w in $What) {
  $cp = New-Object System.CodeDom.Compiler.CompilerParameters; $cp.CompilerOptions = '/optimize+'; $cp.GenerateInMemory = $true
  [void]$cp.ReferencedAssemblies.AddRange(@('System.dll','System.Core.dll','System.Drawing.dll'))
  Add-Type -TypeDefinition (Get-Content "$here\$w.cs" -Raw) -CompilerParameters $cp
  if ($w -eq 'Mus') { [Mus]::Run("$out\snd") } elseif ($w -eq 'World') { [World]::Run("$out\baked","$here\old_world.json") } elseif ($w -eq 'Tex') { [Tex]::Run("$out\baked") } else { [Snd]::Run("$out\snd") }
}
