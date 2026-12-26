Param
(
	[Parameter(Mandatory = $False)]
	[System.String[]]
	$Languages	=	@()
)

$CLREdition					=	If ([System.Environment]::Version.Major -Gt 4) { "Core" } Else { "Framework" }
$EnvironmentFilePath		=	$Env:REPOSITORY_ENVIRONMENT_FILE_PATH
$EnvironmentVariables		=	@{}
$Packages					=	New-Object "$([System.Collections.Generic.List[String]])"
$ProjectAssemblyName		=	"Automation.$(If ([System.Environment]::Version.Major -Gt 4) { "Multiplatform" } Else { "Framework" }).$([System.Environment]::Version.Major).dll"
$ProjectDirectory			=	[System.IO.Directory]::GetParent($MyInvocation.MyCommand.Definition).Parent
$ProjectName				=	$ProjectDirectory.Name
$ProjectVersion				=	Get-ChildItem	-Path			"$([System.IO.Path]::Combine($ProjectDirectory.FullName, $ProjectAssemblyName))"	`
							|	Select-Object	-ExpandProperty	"VersionInfo"
							|	Select-Object	-ExpandProperty	"FileVersion"
$ScriptName					=	[System.IO.Path]::GetFileNameWithoutExtension($MyInvocation.MyCommand.Definition)
$ScriptPath					=	[System.IO.Path]::GetDirectoryName($MyInvocation.MyCommand.Definition)
$Verbose					=	$VerbosePreference -Eq [System.Management.Automation.ActionPreference]::Continue

Add-Type		-Path		"$($ScriptPath)/../$($ProjectAssemblyName)"
Import-Module	-Name		"$($ScriptPath)/../Tools/Write-Event.psm1"
Set-StrictMode	-Version	Latest

$Target						=	If ([System.Environment]::Version.Major -Gt 4) { [Automation.Multiplatform.Setup.Target]::Current }

<#
VSCode Forks:

Code-OSS
Codeium
Codium
Cody
Cursor
Eclipse Theia
IDX
Kite
Lapce
MrCode
Trae
Vibe
Vite
VSCodium
Windsurf
Zed
#>

Function Add-PackagesToInstall
{
	if (($Languages.Length -Eq 0) -Or ([System.Array[System.String]].Exists(@("C", "C++"), $Languages.Contains)))
	{
		Switch([System.Environment]::OSVersion.Platform)
		{
			"$([System.PlatformID]::Unix)"
			{
				If ($IsLinux)
				{
					$Packages.AddRange(@("clang", "gcc"))
				}

				If ($IsMacOS)
				{
					$Packages.AddRange(@("llvm", "gcc"))
				}
			}

			"$([System.PlatformID]::Win32NT)"
			{
				$Packages.AddRange(@("LLVM", "GCC"))
			}
		}
	}

	if (($Languages.Length -Eq 0) -Or ([System.Array[System.String]].Exists(@("C#", "F#", "VB.NET"), $Languages.Contains)))
	{
		Switch([System.Environment]::OSVersion.Platform)
		{
			"$([System.PlatformID]::Unix)"
			{
				$Packages.Add("dotnet-sdk")
			}

			"$([System.PlatformID]::Win32NT)"
			{
				$Packages.Add(".NET SDK")
			}
		}
	}

	if (($Languages.Length -Eq 0) -Or ($Languages.Contains("Java")))
	{
		Switch([System.Environment]::OSVersion.Platform)
		{
			"$([System.PlatformID]::Unix)"
			{
				If ($IsLinux)
				{
					$Packages.Add("jdk-openjdk")
				}

				If ($IsMacOS)
				{
					$Packages.Add("openjdk")
				}
			}

			"$([System.PlatformID]::Win32NT)"
			{
				$Packages.Add("OpenJDK")
			}
		}
	}

	if (($Languages.Length -Eq 0) -Or ($Languages.Contains("Python")))
	{
		$Packages.Add("Python")
	}

	if (($Languages.Length -Eq 0) -Or ($Languages.Contains("TypeScript")))
	{
		Switch([System.Environment]::OSVersion.Platform)
		{
			"$([System.PlatformID]::Unix)"
			{
				If ($IsLinux)
				{
					$Packages.Add("nodejs")
					$Packages.Add("npm")
					$Packages.Add("typescript")
				}

				If ($IsMacOS)
				{
					$Packages.Add("node")
					$Packages.Add("typescript")
				}
			}

			"$([System.PlatformID]::Win32NT)"
			{
				$Packages.Add("Node.js")
			}
		}
	}
}

Function Test-SetupWorkloads
{
	$Error			=	0
	$VSCodeFork		=	""
	$VSCodeForks	=	@("VSCodium", "Visual Studio Code")

	Write-Event	-Event		"Information"																							`
				-Identify																											`
				-ScriptName	$ScriptName																								`
				-Text		@("Running §Build Automation Setup $($CLREdition) $($ProjectVersion)§")

	Add-PackagesToInstall

	Try
	{
		$Target.Update()
	}
	Catch
	{
		Write-Event	-Event		"Error"																								`
					-Identify																										`
					-Text		$_.Exception.Message
	}

	ForEach ($Package In $Packages)
	{
		$Found	=	$False
		ForEach ($Symbol In $Target.Symbols)
		{
			If ($Symbol.Name.Equals($Package.Name, [System.StringComparison]::InvariantCultureIgnoreCase))
			{
				$Found	=	$True

				Break
			}
		}

		If (-Not $Found)
		{
			$Error	++

			Write-Event	-Event	"Error"																								`
						-Text	"The package $($Package) is not installed."
		}
	}

	ForEach ($Fork in $VSCodeForks)
	{
		If ($Null -Ne $Target.Symbols.Contains($Fork.ToLowerInvariant()))
		{
			$VSCodeFork	=	$Fork

			Break
		}
	}

	If ([System.String]::IsNullOrEmpty($VSCodeFork))
	{
		$Error	++

		Write-Event	-Event	"Error"																									`
					-Text	"Visual Studio Code or its fork, VSCodium is not installed."
	}

	Return $Error
}

Function Get-LanguageIndependentVariables
{
	$LanguageIndependentSection	=	@{}
	
	$LanguageIndependentSection.Add("BUILD_AUTOMATION_RUNTIME_VERSION", "$($CLREdition)/$($ProjectVersion)")

	Return	$LanguageIndependentSection
}

Function Write-EnvironmentVariables
{
	If ($EnvironmentFilePath -NotMatch "\S")
	{
		$ApplicationDataPath	=	[System.Environment]::GetFolderPath([System.Environment+SpecialFolder]::ApplicationData)
		$EnvironmentFilePath	=	[System.IO.Path]::Combine($ApplicationDataPath, "repository.env")
	}

	$EnvironmentFileContents	=	New-Object	-TypeName	"$([System.Text.StringBuilder])"
	$Languages					=	$EnvironmentVariables.Keys.GetEnumerator()														`
								|	Sort-Object

	ForEach ($Language In $Languages.GetEnumerator())
	{
		$Keys	=	$EnvironmentFileContents[$Language].Keys																		`
				|	Sort-Object

		If ($Language -NotMatch "\S")
		{
			$EnvironmentFileContents.AppendLine("# Language independent variables.")									|	Out-Null

			ForEach ($Key In $Keys.GetEnumerator())
			{
				$EnvironmentFileContents.AppendLine("$($Key)`t=`t$($Language[$Key])")									|	Out-Null
			}
		}
		Else
		{
			$EnvironmentFileContents.AppendLine("# $($Language)) variables.")											|	Out-Null

			ForEach ($Key In $Keys.GetEnumerator())
			{
				$EnvironmentFileContents.AppendLine("$($Key)`t=`t$($Language[$Key])")									|	Out-Null
			}
		}

		$EnvironmentFileContents.AppendLine()																			|	Out-Null
	}

	Try
	{
		[System.IO.File]::WriteAllText($EnvironmentFilePath, $EnvironmentFileContents.ToString())

		Write-Event	-Cached																											`
					-Event		"Success"																							`
					-ScriptName	$ScriptName																							`
					-Text		@("The environment file §$($EnvironmentFilePath)§ was written to a secondary storage device.") # Display name of storage device.

		If ($Verbose)
		{
			Write-Event	-Append																										`
						-Cached																										`
						-Event		"Information"																					`
						-ScriptName	$ScriptName																						`
						-Text		@("All §$($ProjectName)§ scripts will use the environment file §$($EnvironmentFilePath)§.")
		}
	}
	Catch
	{
		Write-Event	-Cached																											`
					-Event		"Error"																								`
					-ScriptName	$ScriptName																							`
					-Text		@("The environment file §$($EnvironmentFilePath)§ was not written to secondary storage device.")
	}
}

Test-SetupWorkloads