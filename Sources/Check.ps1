#!/usr/bin/pwsh
Param
(
	[Parameter(Mandatory = $False)]
	[System.String]
	$Language,

	[Parameter(Mandatory = $False)]
	[System.Management.Automation.SwitchParameter]
	$VerboseOutput
)

$EnvironmentFile	=	"../../../../repository.env"
$ScriptName			=	[System.IO.Path]::GetFileNameWithoutExtension($MyInvocation.MyCommand.Definition)
$ScriptPath			=	[System.IO.Path]::GetDirectoryName($MyInvocation.MyCommand.Definition)

Import-Module	-Name	"$($ScriptPath)/Tools/Get-HostOperatingSystemFriendlyName.psm1"
Import-Module	-Name	"$($ScriptPath)/Tools/Install-OperatingSystemPackage.psm1"
Import-Module	-Name	"$($ScriptPath)/Tools/Test-ToolchainPath.psm1"
Import-Module	-Name	"$($ScriptPath)/Tools/Write-Copyright.psm1"
Import-Module	-Name	"$($ScriptPath)/Tools/Write-Event.psm1"

Write-Event	-Event		"Information"																								`
			-Identify																												`
			-ScriptName	$ScriptName																									`
			-Text		@("The environment configuration will be checked.")

Write-Copyright	-Author		"Anirban Sarkar"																						`
				-Date		$([System.DateTime]::FromOADate(46023))																	`
				-ScriptName	$ScriptName																								`
				-Term		$([System.DateTime]::Now - [System.DateTime]::FromOADate(46023))

Write-Host

ForEach ($EnvironmentVariable In (Get-Content -Raw $EnvironmentFile | ConvertFrom-StringData).GetEnumerator())
{
	$Name	=	$EnvironmentVariable.Name
	$Value	=	$EnvironmentVariable.Value

	If ($Null -Eq [System.Environment]::GetEnvironmentVariable($Name))
	{
		[System.Environment]::SetEnvironmentVariable($Name, $Value, [System.EnvironmentVariableTarget]::Process)
	}
}

If ([System.Environment]::Version.Major -Ge 8)
{
	If (-Not [System.Environment]::IsPrivilegedProcess)
	{
		Write-Event	-Event		"Error"																								`
					-Identify																										`
					-ScriptName	$ScriptName																							`
					-Text		@("Administrative privileges are required.")

		Exit
	}

	Add-Type	-Path	"$([System.IO.Path]::Combine($ScriptPath, "Automation.Multiplatform.dll"))"
}
ElseIf ($Env:OS -Eq "Windows_NT")
{
	$CurrentUser	=	[Security.Principal.WindowsIdentity]::GetCurrent()
	$Principal		=	New-Object	-TypeName		"Security.Principal.WindowsPrincipal"											`
									-ArgumentList	$CurrentUser

	If (-Not $Principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator))
	{
		Write-Event	-Event		"Error"																								`
					-Identify																										`
					-ScriptName	$ScriptName																							`
					-Text		@("Administrative privileges are required.")

		Exit
	}

	Add-Type	-Path	"$([System.IO.Path]::Combine($ScriptPath, "Automation.Legacy.dll"))"
}
Else
{
	$FriendlyName	=	Get-HostOperatingSystemFriendlyName

	Write-Event	-Event		"Error"																									`
				-Identify																											`
				-ScriptName	$ScriptName																								`
				-Text		@("Platform $($FriendlyName) is not supported.")

	Exit
}

If ([System.String]::IsNullOrWhiteSpace($Env:IDEPATH))
{
	$EnvironmentFilePath	=	[System.IO.Path]::GetFullPath($EnvironmentFile)

	Write-Event	-Event		"Error"																									`
				-ScriptName	$ScriptName																								`
				-Text		@("The §IDEPATH§ environment variable is not set.", "Set it in §$($EnvironmentFilePath)§ or the §OS§.")

	Exit
}
ElseIf (![System.IO.File]::Exists($Env:IDEPATH))
{
	Write-Event	-Event		"Error"																									`
				-ScriptName	$ScriptName																								`
				-Text		@("The §IDEPATH§ environment variable is set as §$($Env:IDEPATH)§, which does not exist.")

	Exit
}
ElseIf ($VerboseOutput)
{
	Try
	{
		[Automation.Multiplatform.Setup.Target]::Current.Update()
	}
	Catch
	{
		Write-Event	-Event		"Error"																								`
					-ScriptName	$ScriptName																							`
					-Text		@($_.Exception.Message)
	}

	$Symbols		=	[Automation.Multiplatform.Setup.Target]::Current.Symbols
	$VSCode			=	$False

	ForEach($Symbol In $Symbols)
	{
		If (($Symbol.Key -Eq "code") -Or ($Symbol.Key -Eq "vscode"))
		{
			$VSCode	=	$True
		}
	}

	If (-Not $VSCode)
	{
		Install-OperatingSystemPackage	-Event			"Warning"																	`
										-Name			"Microsoft Visual Studio Code"												`
										-PackageName	"code"																		`
										-ScriptName		$ScriptName														|	Out-Null
	}
}

If (("C" -Eq $Language) -Or ("C++" -Eq $Language) -Or [System.String]::IsNullOrEmpty($Language))
{
	Test-ToolchainPath	-ScriptName	$ScriptName																						`
						-Toolchain	"cl"																				|	Out-Null

	$Clang	=	Test-ToolchainPath	-ScriptName	$ScriptName																			`
									-Toolchain	"clang"

	If (-Not $Clang)
	{
		Install-OperatingSystemPackage	-Event			"Warning"																	`
										-Name			"LLVM/Clang"																`
										-PackageName	"clang"																		`
										-ScriptName		$ScriptName														|	Out-Null
	}

	$GCC	=	Test-ToolchainPath	-ScriptName	$ScriptName																			`
									-Toolchain	"gcc"

	If (-Not $GCC)
	{
		Install-OperatingSystemPackage	-Event			"Warning"																	`
										-Name			"GNU Compiler Collection"													`
										-PackageName	"gcc"																		`
										-ScriptName		$ScriptName														|	Out-Null
	}
}

If (("C#" -Eq $Language) -Or [System.String]::IsNullOrEmpty($Language))
{
	$DotNet	=	Test-ToolchainPath	-ScriptName	$ScriptName																			`
						-Toolchain	"dotnet"

	If (-Not $DotNet)
	{
		Install-OperatingSystemPackage	-Event			"Warning"																	`
										-Name			"Microsoft .NET Software Development Kit"									`
										-PackageName	"dotnet-sdk"																`
										-ScriptName		$ScriptName														|	Out-Null
	}

	Test-ToolchainPath	-ScriptName	$ScriptName																						`
						-Toolchain	"msbuild"																			|	Out-Null
}

If (("Java" -Eq $Language) -Or [System.String]::IsNullOrEmpty($Language))
{
	Test-ToolchainPath	-ScriptName	$ScriptName																						`
						-Toolchain	"jar"																				|	Out-Null

	$Java	=	Test-ToolchainPath	-ScriptName	$ScriptName																			`
						-Toolchain	"javac"

	If (-Not $Java)
	{
		Install-OperatingSystemPackage	-Event			"Warning"																	`
										-Name			"Java Development Kit (OpenJDK)"											`
										-PackageName	"jdk-openjdk"																`
										-ScriptName		$ScriptName														|	Out-Null
	}
}

If (("Python" -Eq $Language) -Or [System.String]::IsNullOrEmpty($Language))
{
	$Python	=	Test-ToolchainPath	-ScriptName	$ScriptName																			`
									-Toolchain	"python"

	If (-Not $Python)
	{
		Install-OperatingSystemPackage	-Event			"Warning"																	`
										-Name			"Python 3"																	`
										-PackageName	"python"																	`
										-ScriptName		$ScriptName														|	Out-Null
	}
}