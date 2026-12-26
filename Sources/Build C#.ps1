#!/usr/bin/pwsh
Param
(
	[Parameter(Mandatory = $True)]
	[System.String]
	$BuildConfiguration,

	[Parameter(Mandatory = $True)]
	[System.String]
	$ProjectName,

	[Parameter(Mandatory = $True)]
	[System.String]
	$ProjectPath,

	[Parameter(Mandatory = $True)]
	[System.String]
	$Toolchain,

	[Parameter(Mandatory = $False)]
	[System.Management.Automation.SwitchParameter]
	$VerboseOutput
)

$ScriptPath			=	[System.IO.Path]::GetDirectoryName($MyInvocation.MyCommand.Definition)

Import-Module	-Name	"$($ScriptPath)/Tools/Convert-TimeSpan.psm1"
Import-Module	-Name	"$($ScriptPath)/Tools/Test-ProjectPath.psm1"
Import-Module	-Name	"$($ScriptPath)/Tools/Write-Copyright.psm1"
Import-Module	-Name	"$($ScriptPath)/Tools/Write-Event.psm1"

$ScriptName			=	[System.IO.Path]::GetFileNameWithoutExtension($MyInvocation.MyCommand.Definition).Split(" ")[0]
$ToolchainCommand	=	Get-Command			-ErrorAction	"$([System.Management.Automation.ActionPreference]::SilentlyContinue)"	`
											-Name			"$($Toolchain)"
$ToolchainPath		=	@($ToolchainCommand)[0].Path

If ($Null -Eq $ToolchainPath)
{
	Write-Event	-Event		"Error"																									`
				-Identify																											`
				-ScriptName	$ScriptName																								`
				-Text		@("The path to the toolchain §$($Toolchain)§ cannot be resolved.")

	Exit
}
Else
{
	$Arguments			=	"$(If ($Toolchain -Eq "msbuild") { "--nologo" }) --version"
	$ToolchainVersion	=	Invoke-Expression	-Command		"& ""$($ToolchainPath)"" $($Arguments)"
}

Test-ProjectPath	-ErrorMessage	"Project path §$($ProjectPath)§ does not exist."												`
					-InputPrompt	"Type in the project (*.csproj) path:"															`
					-Path			$([ref]$ProjectPath)																			`
					-PathExists		$True																							`
					-PathType		$([Microsoft.PowerShell.Commands.TestPathType]::Leaf)											`
					-ScriptName		$ScriptName

If ($VerboseOutput)
{
	Write-Event	-Event		"Information"																							`
				-Identify																											`
				-ScriptName	$ScriptName																								`
				-Text		@("§$($ProjectName)§ will be built using §$($ToolchainPath) $($ToolchainVersion)§.")
}
Else
{
	Write-Event	-Event		"Information"																							`
				-Identify																											`
				-ScriptName	$ScriptName																								`
				-Text		@("§$($ProjectName)§ will be built using §$($Toolchain) $($ToolchainVersion)§.")
}

Write-Copyright	-Author		"Anirban Sarkar"																						`
				-Date		$([System.DateTime]::Now)																				`
				-ScriptName	$ScriptName																								`
				-Term		$([System.TimeSpan]::FromDays(365))

If ($Toolchain -Eq "dotnet")
{
	$TimeSpan	=	Measure-Command	-Expression																						`
	{
		$Arguments	=	"-c $($BuildConfiguration) --no-incremental"
		$Output		=	Invoke-Expression	-Command	"& ""$($ToolchainPath)"" build ""$($ProjectPath)"" $($Arguments)"
	}
}
ElseIf ($Toolchain -Eq "msbuild")
{
	$TimeSpan	=	Measure-Command	-Expression																						`
	{
		$Arguments	=	"-p:Configuration=$($BuildConfiguration)"
		$Output		=	Invoke-Expression	-Command	"& ""$($ToolchainPath)"" ""$($ProjectPath)"" $($Arguments)"
	}
}

$Errors				=	0
$Newline			=	$True
$ProjectPath		=	[System.IO.Path]::GetDirectoryName($ProjectPath)
$Warnings			=	0

Write-Host

ForEach ($Line In $Output)
{
	If ($Line -Match "Build (FAILED|succeeded).")
	{
		Break
	}

	If ($Line -Match "^[^>]+: error")
	{
		Write-Event	-Event		"Error"																								`
					-ScriptName	$ScriptName																							`
					-Text		@($Line)

		++$Errors
	}
	ElseIf ($Line -Match "^[^>]+: warning")
	{
		Write-Event	-Event		"Warning"																							`
					-ScriptName	$ScriptName																							`
					-Text		@($Line)

		++$Warnings
	}
}

If (($Errors -Gt 0) -Or ($Warnings -Gt 0))
{
	Write-Host
}

Add-Content	-Path	"$([System.IO.Path]::Combine($ProjectPath, "Build.log"))"														`
			-Value	"$([System.Environment]::Newline)"

If ($Toolchain -Eq "dotnet")
{
	Add-Content	-Path	"$([System.IO.Path]::Combine($ProjectPath, "Build.log"))"													`
				-Value	"$([System.DateTime]::Now): ""$($ToolchainPath)"" build ""$($ProjectPath)"" --no-incremental"
}
Add-Content	-Path	"$([System.IO.Path]::Combine($ProjectPath, "Build.log"))"														`
			-Value	"$([System.String]::Join([System.Environment]::Newline, $Output))"

$Time				=	Convert-TimeSpan	-Date:		$False																		`
											-Time:		$True																		`
											-TimeSpan	$TimeSpan

If ($Errors -Gt 0)
{
	$Text	=	"Failed to build §$($ProjectName)§ with $($Errors) error$(If ($Errors -Ne 1) { "s" })"

	If ($Warnings -Gt 0)
	{
		$Text	+=	" and $($Warnings) warning$(If ($Warnings -Ne 1) { "s" })"
	}

	Write-Event	-Event		"Error"																									`
				-Identify																											`
				-ScriptName	$ScriptName																								`
				-Text		@("$($Text) in $($Time).")
}
Else
{
	$Text	=	"Built §$($ProjectName)§"

	If ($Warnings -Gt 0)
	{
		$Text	+=	" with $($Warnings) warning$(If ($Warnings -Ne 1) { "s" })"
	}

	Write-Event	-Event		$(If ($Warnings -Gt 0) { "Warning" } Else { "Success" })												`
				-Identify																											`
				-ScriptName	$ScriptName																								`
				-Text		@("$($Text) in $($Time).")
}