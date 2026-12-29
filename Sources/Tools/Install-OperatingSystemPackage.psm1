$ModulePath			=			[System.IO.Path]::GetDirectoryName($MyInvocation.MyCommand.Definition)

Import-Module		-Name		"$($ModulePath)/Write-Event.psm1"
Set-StrictMode		-Version	Latest

Function Install-OperatingSystemPackage
{
	<#
	.Description
	Installs a package for the operating system using a package manager, if present.

	.Example
	# Installs Microsoft Visual Studio Code (Code-OSS).
	$Installed	=	Install-OperatingSystemPackage	-Event			"Information"													`
													-Name			"Microsoft Visual Studio Code"									`
													-PackageName	"code"															`
													-ScriptName		"Setup"

	.Synopsis
	Installs a package for the operating system.
	#>
	Param
	(
		[Parameter(Mandatory = $True)]
		[ValidateSet("Error", "Information", "Input", "Success", "Warning", IgnoreCase = $False)]
		[System.String]
		$Event,

		[Parameter(Mandatory = $True)]
		[System.String]
		$Name,

		[Parameter(Mandatory = $True)]
		[System.String]
		$PackageName,

		[Parameter(Mandatory = $True)]
		[System.String]
		$ScriptName
	)

	Try
	{
		$PackageManager	=	[Automation.Multiplatform.Setup.Target]::Current.PackageManager
	}
	Catch
	{
		$PackageManager	=	$Null
	}

	If ($Null -Ne $PackageManager)
	{
		Write-Event	-Event		$Event																								`
					-ScriptName	$ScriptName																							`
					-Text		@("§$($Name)§ is not installed, installing using §$($PackageManager.Name)§.")

		Try
		{
			$PackageManager.Install($PackageName)

			Write-Event	-Event		"Success"																						`
						-ScriptName	$ScriptName																						`
						-Text		@("§$($Name)§ installed successfully using §$($PackageManager.Name)§.")

			Return	$True
		}
		Catch
		{
			Write-Event	-Event		"Error"																							`
						-ScriptName	$ScriptName																						`
						-Text		@("Could not install §$($Name)§ using §$($PackageManager.Name)§: $($_.Exception.Message).")

			Return	$False
		}
	}
	Else
	{
		Write-Event	-Event		"Error"																								`
					-ScriptName	$ScriptName																							`
					-Text		@("§$($Name)§ is not installed.")

		Return	$False
	}
}

Export-ModuleMember	-Function	@("Install-OperatingSystemPackage")