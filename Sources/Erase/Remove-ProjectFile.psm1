$ModulePath		=			[System.IO.Path]::GetDirectoryName($MyInvocation.MyCommand.Definition)

Import-Module	-Name		"$($ModulePath)/../Tools/Test-ProjectPath.psm1"
Import-Module	-Name		"$($ModulePath)/../Tools/Write-Event.psm1"
Set-StrictMode	-Version	Latest

Function Remove-ProjectFile
{
	Param
	(
		[Parameter(Mandatory = $False)]
		[System.String]
		$Description,

		[Parameter(Mandatory = $True)]
		[System.String]
		$Path,

		[Parameter(Mandatory = $True)]
		[System.String]
		$ScriptName,

		[Parameter(Mandatory = $True)]
		[System.String]
		$ProjectName,

		[Parameter(Mandatory = $True)]
		[System.Boolean]
		$VerboseOutput
	)

	If ([System.String]::IsNullOrWhiteSpace($Description))
	{
		$Description	=	"file"
	}
	Else
	{
		$Description	=	$Description.ToLowerInvariant()
	}

	$ErrorMessage	=	"Project §$($ProjectName)§ §$($Description)§ path §$($Path)§ does not exist."
	$InputPrompt	=	"Type in the $(If ($Description -Ne "file") { "project" }) §$($Description)§ path:"

	Test-ProjectPath	-ErrorMessage	$ErrorMessage																				`
						-InputPrompt	$InputPrompt																				`
						-Path			$([ref]$Path)																				`
						-PathExists		$True																						`
						-PathType		$([Microsoft.PowerShell.Commands.TestPathType]::Leaf)										`
						-ScriptName		$ScriptName

	Try
	{
		Clear-Content	-ErrorAction	$([System.Management.Automation.ActionPreference]::Stop)									`
						-Force																										`
						-LiteralPath	$Path

		Write-Event	-Event		"Success"																							`
					-Identify																										`
					-ScriptName	$ScriptName																							`
					-Text		@("Erased $($Description): $([System.IO.Path]::GetFullPath($Path))")
	}
	Catch
	{
		WWrite-Event	-Event		"Error"																							`
						-Identify																									`
						-ScriptName	$ScriptName																						`
						-Text		@("The $($Description) could not be erased.")
	}
}

Export-ModuleMember	-Function	@("Remove-ProjectFile")