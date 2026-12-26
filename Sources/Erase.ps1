#!/usr/bin/pwsh
Param
(
	[Parameter(Mandatory = $False)]
	[System.String]
	$Description,

	[Parameter(Mandatory = $True)]
	[System.String]
	$Path,

	[Parameter(Mandatory = $True)]
	[System.IO.FileAttributes]
	$PathType,

	[Parameter(Mandatory = $True)]
	[System.String]
	$ProjectName,

	[Parameter(Mandatory = $False)]
	[System.Management.Automation.SwitchParameter]
	$VerboseOutput
)

Import-Module	-Name	"Microsoft.PowerShell.Management"
Import-Module	-Name	"Microsoft.PowerShell.Utility"

$ScriptName		=	[System.IO.Path]::GetFileNameWithoutExtension($MyInvocation.MyCommand.Definition)
$ScriptPath		=	[System.IO.Path]::GetDirectoryName($MyInvocation.MyCommand.Definition)

If ($PathType.HasFlag([System.IO.FileAttributes]::Directory))
{
	Import-Module	-Name	"$($ScriptPath)/Erase/Remove-ProjectDirectory.psm1"
	Import-Module	-Name	"$($ScriptPath)/Tools/Write-Copyright.psm1"
	Import-Module	-Name	"$($ScriptPath)/Tools/Write-Event.psm1"

	If ([System.String]::IsNullOrWhiteSpace($Description))
	{
		$Title	=	"The directory §$($Path)§"
	}
	Else
	{
		$Title	=	"The §$($Description)§ directory$(If ($VerboseOutput) { ", §$($Path)§" })"
	}

	Write-Event	-Event		"Information"																							`
				-Identify																											`
				-ScriptName	$ScriptName																								`
				-Text		@("$($Title) will be erased.")

	Write-Copyright	-Author		"Anirban Sarkar"																					`
					-Date		$([System.DateTime]::Now)																			`
					-ScriptName	$ScriptName																							`
					-Term		$([System.TimeSpan]::FromDays(365))

	Write-Host

	Remove-ProjectDirectory	-Description	$Description																			`
							-Path			$Path																					`
							-ProjectName	$ProjectName																			`
							-ScriptName		$ScriptName																				`
							-VerboseOutput	$VerboseOutput
}
Else
{
	Import-Module	-Name	"$($ScriptPath)/Erase/Remove-ProjectFile.psm1"
	Import-Module	-Name	"$($ScriptPath)/Tools/Write-Copyright.psm1"
	Import-Module	-Name	"$($ScriptPath)/Tools/Write-Event.psm1"

	If ([System.String]::IsNullOrWhiteSpace($Description))
	{
		$Title	=	"The file §$($Path)§"
	}
	Else
	{
		$Title	=	"The §$($Description)§ file$(If ($VerboseOutput) { ", §$($Path)§" })"
	}

	Write-Event	-Event		"Information"																							`
				-Identify																											`
				-ScriptName	$ScriptName																								`
				-Text		@("$($Title) will be erased.")

	Write-Copyright	-Author		"Anirban Sarkar"																					`
					-Date		$([System.DateTime]::Now)																			`
					-ScriptName	$ScriptName																							`
					-Term		$([System.TimeSpan]::FromDays(365))

	Write-Host

	Remove-ProjectFile	-Description	$Description																				`
						-Path			$Path																						`
						-ProjectName	$ProjectName																				`
						-ScriptName		$ScriptName																					`
						-VerboseOutput	$VerboseOutput
}