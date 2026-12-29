$ModulePath		=				[System.IO.Path]::GetDirectoryName($MyInvocation.MyCommand.Definition)

Import-Module	-Name			"$($ModulePath)/Write-Event.psm1"
Set-StrictMode	-Version		Latest

Function Test-ToolchainPath
{
	<#
	.Description
	Tests whether a path to a toolchain is valid.

	.Example
	# Test whether the path to the toolchain GCC (GNU Compiler Collection) is valid.
	$GCCIsInstalled	=	Test-ToolchainPath	-ScriptName	"Setup"																		`
											-Toolchain	"gcc"

	.Synopsis
	Tests whether a path to a toolchain is valid.
	#>
	Param
	(
		[Parameter(Mandatory = $True)]
		[System.String]
		$ScriptName,

		[Parameter(Mandatory = $True)]
		[System.String]
		$Toolchain
	)

	$ToolchainCommand	=	Get-Command	-ErrorAction	"$([System.Management.Automation.ActionPreference]::SilentlyContinue)"		`
										-Name			"$($Toolchain)"
	Try
	{
		$ToolchainPath		=	@($ToolchainCommand)[0].Path
	}
	Catch
	{
		$ToolchainPath		=	$Null
	}

	If ($Null -Eq $ToolchainPath)
	{
		Write-Event	-Event		"Warning"																							`
					-ScriptName	$ScriptName																							`
					-Text		@("The path to the toolchain §$($Toolchain)§ cannot be resolved.")

		Return	$False
	}

	Return	$True
}

Export-ModuleMember		-Function	@("Test-ToolchainPath")