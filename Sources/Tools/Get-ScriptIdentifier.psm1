Set-StrictMode		-Version	Latest

Function Get-ScriptIdentifier
{
	<#
	.Description
	Gets the script identifier or delimeter as a fixed length string representation.

	.Example
	# Get script identifier.
	$ScriptIdentifier = Get-ScriptIdentifier	-AllowedLength	6																	`
												-ScriptName	"Script"

	.Synopsis
	Gets the script identifier or delimeter.
	#>
	Param
	(
		# ScriptName length ranges from a minimum of 1 character to the standard value of maximum UNIX path length, PATH_MAX.
		[Parameter(Mandatory = $False)]
		[ValidateRange(1, 4096)]
		[System.Int32]
		$AllowedLength	=	5,

		[Parameter(Mandatory = $False)]
		[System.Management.Automation.SwitchParameter]
		$Delimeter,

		[Parameter(Mandatory = $True)]
		[System.String]
		$ScriptName
	)
	
	$Separator	=	" $("-" * [System.Math]::Max(0, $AllowedLength - $ScriptName.Length))>"
	
	If ($Delimeter)
	{
		Return 	"$(" " * $AllowedLength) >"
	}

	If ($AllowedLength -Lt $ScriptName.Length)
	{
		$ScriptName	=	"$($ScriptName.Substring(0, $AllowedLength - 1))…"
	}

	Return 	"$($ScriptName)$($Separator)"
}

Export-ModuleMember	-Function	@("Get-ScriptIdentifier")