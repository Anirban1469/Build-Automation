$ModulePath			=			[System.IO.Path]::GetDirectoryName($MyInvocation.MyCommand.Definition)
$Verbose			=			$VerbosePreference -Eq [System.Management.Automation.ActionPreference]::Continue

Import-Module		-Name		"$($ModulePath)/Write-Event.psm1"
Set-StrictMode		-Version	Latest

Function Write-Copyright
{
	Param
	(
		[Parameter(Mandatory = $True)]
		[System.String]
		$Author,

		[Parameter(Mandatory = $True)]
		[System.DateTime]
		$Date,

		[Parameter(Mandatory = $False)]
		[System.String]
		$DateFormat	=	"{0:$(If ($Verbose) { "dddd, MMMM d, " } )yyyy}",

		[Parameter(Mandatory = $True)]
		[System.String]
		$ScriptName,

		[Parameter(Mandatory = $True)]
		[System.TimeSpan]
		$Term
	)

	$BeginningDate	=	$DateFormat	-F	@($Date)
	$ConcludingDate	=	$DateFormat	-F	@($Date.AddTicks($Term.Ticks))
	$Copyright		=	"Copyright $([System.Char] 0x00A9) $($BeginningDate) - $($ConcludingDate) §$($Author)§"
	
	Write-Event	-Append																												`
				-Event		"Information"																							`
				-ScriptName	$ScriptName																								`
				-Text		@("$($Copyright), all rights reserved.")
}

Export-ModuleMember	-Function	@("Write-Copyright")