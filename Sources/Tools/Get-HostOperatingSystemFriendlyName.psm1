$ModulePath			=			[System.IO.Path]::GetDirectoryName($MyInvocation.MyCommand.Definition)

Import-Module		-Name		"$($ModulePath)/ConvertFrom-Ini.psm1"
Set-StrictMode		-Version	Latest

Function Get-HostMacOSFriendlyName
{
	<#
	.Description
	Gets the host macOS name followed by its version number, including the build number.

	.Example
	# Get the macOS’ friendly name as a string.
	$HostMacOSFriendlyName = Get-HostMacOSFriendlyName

	.Synopsis
	Gets the host macOS name followed by its version number.
	#>
	Param()

	$OperatingSystem		=	[System.Environment]::OSVersion
	$OperatingSystemNames	=	ConvertFrom-Ini	-Path	"./OperatingSystemFriendlyNames.ini"

	If ($OperatingSystemNames["macOS"].ContainsKey($OperatingSystem.Version.Major))
	{
		Return 	"macOS $($Names[$OperatingSystem.Version.Major]) $($OperatingSystem.Version)"
	}

	Return 	$Null
}

Function Get-HostOperatingSystemFriendlyName
{
	<#
	.Description
	Gets the host operating system’s friendly name as a string.
	For Mac OS	:	The macOS name followed by its version number, including the build number, is displayed.

	For Linux	:	The distribution name followed by its version number, including the code name, is displayed.
					The information is fetched from the distribution specific os-release file.
	
	For Windows	:	The operating system name followed by its service pack, if present, is displayed.

	.Example
	# Get the host operating system’s friendly name as a string.
	$HostOperatingSystemFriendlyName = Get-HostOperatingSystemFriendlyName

	.Synopsis
	Gets the host operating system’s friendly name.
	#>
	Param()

	Switch ([System.Environment]::OSVersion.Platform)
	{
		"$([System.PlatformID]::Unix)"
		{
			If ($IsLinux)
			{
				Return 	Get-HostLinuxFriendlyName
			}

			If ($IsMacOS)
			{
				Return 	Get-HostMacOSFriendlyName
			}
		}

		"$([System.PlatformID]::Win32NT)"
		{
			Return 	Get-HostWindowsFriendlyName
		}
	}

	Return 	$Null
}

Function Get-HostLinuxFriendlyName
{
	<#
	.Description
	Gets the host Linux distribution name followed by its version number, including the code name.

	.Example
	# Get the Linux’s friendly name as a string.
	$HostLinuxOSFriendlyName = Get-HostLinuxFriendlyName

	.Synopsis
	Gets the host Linux distribution name followed by its version number.
	#>
	Param()

	$Distribution	=	Get-Content		-Path		"/etc/*-release"																`
					|	Select-String	-Pattern	"="																				`
										-Raw																						`
										-SimpleMatch																				`
					|	Join-String		-Separator	"$([System.Environment]::NewLine)"												`
					|	ConvertFrom-StringData

	Return 	"$($Distribution["NAME"].Replace("""", [System.String]::Empty)) $($Distribution["VERSION"])"
}

Function Get-HostWindowsFriendlyName
{
	<#
	.Description
	Gets the host Windows operating system name followed by its service pack, if present.

	.Example
	# Get the Windows OS’ friendly name as a string.
	$HostWindowsOSFriendlyName = Get-HostWindowsFriendlyName

	.Synopsis
	Gets the host Windows operating system name followed by its service pack.
	#>
	Param()

	$OperatingSystem = [System.Environment]::OSVersion

	# PowerShell 2.0 on Windows Server 2003/XP does not contain the Get-CimInstance cmdlet.
	If ($OperatingSystem.Version.Major -Eq 5)
	{
		$Windows	=	Get-WmiObject	-Class			"Win32_OperatingSystem"														`
					|	Select-Object	-ExpandProperty	Caption																		`
										-Property		Caption
	}
	Else
	{
		$Windows	=	Get-CimInstance	-Class			"Win32_OperatingSystem"														`
					|	Select-Object	-ExpandProperty	Caption																		`
										-Property		Caption
	}

	If ($OutputEncoding -Is [System.Text.UTF8Encoding])
	{
		$Windows = $Windows.Replace("(R)", [System.Char] 0x00AE)
	}

	Return 	"$($Windows.Trim()) $($OperatingSystem.ServicePack)"
}

Export-ModuleMember	-Function	@("Get-HostOperatingSystemFriendlyName")