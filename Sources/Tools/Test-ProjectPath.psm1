$ModulePath			=				[System.IO.Path]::GetDirectoryName($MyInvocation.MyCommand.Definition)

Import-Module		-Name			"$($ModulePath)/Write-Event.psm1"
Set-StrictMode		-Version		Latest

Function Test-ProjectPath
{
	Param
	(
		[Parameter(Mandatory = $True)]
		[System.String]
		$ErrorMessage,

		[Parameter(Mandatory = $True)]
		[System.String]
		$InputPrompt,

		[Parameter(Mandatory = $True)]
		[System.Management.Automation.PSReference]
		$Path,

		[Parameter(Mandatory = $True)]
		[System.Boolean]
		$PathExists,
		
		[Parameter(Mandatory = $True)]
		[Microsoft.PowerShell.Commands.TestPathType]
		$PathType,

		[Parameter(Mandatory = $True)]
		[System.String]
		$ScriptName
	)

	While ($True)
	{
		If (($PathExists) -And ($Path.Value -Match "\S"))
		{
			Try
			{
				If (Test-Path	-ErrorAction	$([System.Management.Automation.ActionPreference]::Stop)							`
								-Path			$Path.Value																			`
								-PathType		$PathType)
				{
					Return
				}
			}
			Catch
			{ 
				If($_.Exception.Message -Eq "Access is Denied")
				{
					Write-Event	-Event		"Warning"																				`
								-Identify																							`
								-ScriptName	$ScriptName																				`
								-Text		@("Path is not accessible.")
					Write-Host
					Write-Event	-Event		"Input"																					`
								-Identify																							`
								-ScriptName	$ScriptName																				`
								-Text		@($InputPrompt)

					$Path.Value = Read-Host

					Write-Host

					Continue
				}
			}
		}
		ElseIf ((Test-Path	-ErrorAction	$([System.Management.Automation.ActionPreference]::Stop)								`
							-IsValid																								`
							-Path			$Path.Value) -And ($Path.Value -Match "\S"))
		{
			Switch ([System.IO.FileAttributes]::Directory -BAnd [System.IO.File]::GetAttributes($Path))
			{
				[System.IO.FileAttributes]::Directory
				{
					If ([Microsoft.PowerShell.Commands.TestPathType]::Leaf -Ne $PathType)
					{
						Return
					}
				}

				Default
				{
					If ([Microsoft.PowerShell.Commands.TestPathType]::Container -Ne $PathType)
					{
						Return
					}
				}
			}
		}

		Write-Event	-Event		"Warning"																							`
					-Identify																										`
					-ScriptName	$ScriptName																							`
					-Text		@($ErrorMessage)
		Write-Host
		Write-Event	-Event		"Input"																								`
					-Identify																										`
					-ScriptName	$ScriptName																							`
					-Text		@($InputPrompt)

		$Path.Value = Read-Host

		Write-Host
	}
}

Export-ModuleMember	-Function	@("Test-ProjectPath")