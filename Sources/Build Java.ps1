#!/usr/bin/pwsh
Param
(
	[Parameter(Mandatory = $True)]
	[System.String]
	$ClassPath,

	[Parameter(Mandatory = $True)]
	[System.String]
	$ManifestPath,

	[Parameter(Mandatory = $True)]
	[System.String]
	$OutputPath,

	[Parameter(Mandatory = $True)]
	[System.String]
	$ProjectName,

	[Parameter(Mandatory = $True)]
	[System.String]
	$SourcePath,

	[Parameter(Mandatory = $False)]
	[System.Management.Automation.SwitchParameter]
	$VerboseOutput
)

$ScriptPath			=	[System.IO.Path]::GetDirectoryName($MyInvocation.MyCommand.Definition)

Import-Module	-Name	"Microsoft.PowerShell.Management"
Import-Module	-Name	"$($ScriptPath)/Tools/Convert-TimeSpan.psm1"
Import-Module	-Name	"$($ScriptPath)/Tools/Test-ProjectPath.psm1"
Import-Module	-Name	"$($ScriptPath)/Tools/Write-Copyright.psm1"
Import-Module	-Name	"$($ScriptPath)/Tools/Write-Event.psm1"

$ScriptName			=	[System.IO.Path]::GetFileNameWithoutExtension($MyInvocation.MyCommand.Definition).Split(" ")[0]

Test-ProjectPath	-ErrorMessage	"The manifest path $($ManifestPath) does not exist."											`
					-InputPrompt	"Type in the manifest path:"																	`
					-Path			$([ref]$ManifestPath)																			`
					-PathExists		$True																							`
					-PathType		$([Microsoft.PowerShell.Commands.TestPathType]::Leaf)											`
					-ScriptName		$ScriptName

Test-ProjectPath	-ErrorMessage	"The source path $($SourcePath) does not exist."												`
					-InputPrompt	"Type in the source path:"																		`
					-Path			$([ref]$SourcePath)																				`
					-PathExists		$True																							`
					-PathType		$([Microsoft.PowerShell.Commands.TestPathType]::Container)										`
					-ScriptName		$ScriptName

$ToolchainCommand	=	Get-Command			-ErrorAction	"$([System.Management.Automation.ActionPreference]::SilentlyContinue)"	`
											-Name			"javac"
$ToolchainPath		=	@($ToolchainCommand)[0].Path

If ($Null -Eq $ToolchainPath)
{
	Write-Event	-Event		"Error"																									`
				-Identify																											`
				-ScriptName	$ScriptName																								`
				-Text		@("The path to the toolchain §javac§ cannot be resolved.")

	Exit
}
Else
{
	$ToolchainVersion	=	Invoke-Expression	-Command		"& ""$($ToolchainPath)"" --version"	2>$Null							`
						|	Select-String		-Pattern		"\d+.*"																`
						|	Select-Object		-ExpandProperty	Matches																`
						|	Select-Object		-ExpandProperty	Value
}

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
				-Text		@("§$($ProjectName)§ will be built using §javac $($ToolchainVersion)§.")
}

Write-Copyright	-Author		"Anirban Sarkar"																						`
				-Date		$([System.DateTime]::Now)																				`
				-ScriptName	$ScriptName																								`
				-Term		$([System.TimeSpan]::FromDays(365))

$TimeSpan	=	Measure-Command	-Expression																							`
{
	$Arguments	=	"-d ""$($ClassPath)"" -Xlint:all"
	$Files		=	[System.IO.Directory]::GetFiles($SourcePath, "*", [System.IO.SearchOption]::AllDirectories)

	If ($Files.Count -Eq 0)
	{
		Write-Event	-Event		"Error"																								`
					-Identify																										`
					-ScriptName	$ScriptName																							`
					-Text		@("§$($ProjectName)§ does not contain any source files.")

		Exit
	}

	$Files		=	$Files																											`
				|	ForEach-Object { """$($_)""" }
	$Output		=	Invoke-Expression	-Command	"& ""$($ToolchainPath)"" $($Arguments) $($Files) 2>&1"
}

$Errors				=	0
$ProjectPath		=	[System.IO.Path]::GetDirectoryName($SourcePath)
$Warnings			=	0

Write-Host

ForEach ($Line In $Output)
{
	If ($Line -Match "^.+: error")
	{
		Write-Event	-Event		"Error"																								`
					-ScriptName	$ScriptName																							`
					-Text		@($Line)

		++$Errors
	}
	ElseIf ($Line -Match "^.+: warning")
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

Add-Content	-Path	"$([System.IO.Path]::Combine($ProjectPath, "Build.log"))"														`
			-Value	"$([System.DateTime]::Now): ""$($ToolchainPath)"" -d ""$($ClassPath)"" -Xlint:all $($Files)"

If ($Null -Eq $Output)
{
	$Output	=	""
}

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

	Exit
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

$ToolchainCommand	=	Get-Command			-ErrorAction	"$([System.Management.Automation.ActionPreference]::SilentlyContinue)"	`
											-Name			"jar"
$ToolchainPath		=	@($ToolchainCommand)[0].Path

If ($Null -Eq $ToolchainPath)
{
	Write-Event	-Event		"Error"																									`
				-Identify																											`
				-ScriptName	$ScriptName																								`
				-Text		@("The path to the toolchain §jar§ cannot be resolved.")

	Exit
}
Else
{
	$ToolchainVersion	=	Invoke-Expression	-Command		"& ""$($ToolchainPath)"" --version"		2>$Null						`
						|	Select-String		-Pattern		"\d+.*"																`
						|	Select-Object		-ExpandProperty	Matches																`
						|	Select-Object		-ExpandProperty	Value
}

Write-Host

If ($VerboseOutput)
{
	Write-Event	-Event		"Information"																							`
				-Identify																											`
				-ScriptName	$ScriptName																								`
				-Text		@("§$($ProjectName)§ will be archived using §$($ToolchainPath) $($ToolchainVersion)§.")
}
Else
{
	Write-Event	-Event		"Information"																							`
				-Identify																											`
				-ScriptName	$ScriptName																								`
				-Text		@("§$($ProjectName)§ will be archived using §jar $($ToolchainVersion)§.")
}

$TimeSpan	=	Measure-Command	-Expression																							`
{
	$Arguments	=	"-cfm ""$($OutputPath)"" ""$($ManifestPath)"" -C ""$($ClassPath)"" ."
	$Output		=	Invoke-Expression	-Command	"& ""$($ToolchainPath)"" $($Arguments) 2>&1"
}

ForEach ($Line In $Output)
{
	If ($Line -Match "^.+: error")
	{
		Write-Event	-Event		"Error"																								`
					-ScriptName	$ScriptName																							`
					-Text		@($Line)

		++$Errors
	}
	ElseIf ($Line -Match "^.+: warning")
	{
		Write-Event	-Event		"Warning"																							`
					-ScriptName	$ScriptName																							`
					-Text		@($Line)

		++$Warnings
	}
}

Add-Content	-Path	"$([System.IO.Path]::Combine($ProjectPath, "Build.log"))"														`
			-Value	"$([System.DateTime]::Now): ""$($ToolchainPath)"" -cfm ""$($OutputPath)"" $($ManifestPath) -C $($ClassPath) ."

If ($Null -Eq $Output)
{
	$Output	=	""
}

Add-Content	-Path	"$([System.IO.Path]::Combine($ProjectPath, "Build.log"))"														`
			-Value	"$([System.String]::Join([System.Environment]::Newline, $Output))"



Write-Host

$Time				=	Convert-TimeSpan	-Date:		$False																		`
											-Time:		$True																		`
											-TimeSpan	$TimeSpan

If ($Errors -Gt 0)
{
	$Text	=	"Failed to archive §$($ProjectName)§ with $($Errors) error$(If ($Errors -Ne 1) { "s" })"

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
	$Text	=	"Archived §$($ProjectName)§"

	If ($Warnings -Gt 0)
	{
		$Text	+=	" with $($Warnings) warning$(If ($Warnings -Ne 1) { "s" })"
	}

	Write-Event	-Event		$(If ($Warnings -Gt 0) { "Warning" } Else { "Success" })												`
				-Identify																											`
				-ScriptName	$ScriptName																								`
				-Text		@("$($Text) in $($Time).")
}