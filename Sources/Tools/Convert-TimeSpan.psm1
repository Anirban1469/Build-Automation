Set-StrictMode		-Version	Latest

Function Convert-TimeSpan
{
	<#
	.Description
	Converts a TimeSpan object to its human-readable string representation, both date and time parts being optional.

	.Example
	# Convert a TimeSpan object to its human-readable time string representation.
	Convert-TimeSpan	-Date:		$False																							`
						-Time:		$True																							`
						-TimeSpan	$TimeSpan

	.Synopsis
	Converts a TimeSpan object to its human-readable string representation.
	#>
	[OutputType([System.String])]
	Param
	(
		[Parameter(Mandatory = $False)]
		[System.Management.Automation.SwitchParameter]
		$Date,

		[Parameter(Mandatory = $False)]
		[System.Management.Automation.SwitchParameter]
		$Time,

		[Parameter(Mandatory = $True, ValueFromPipeline = $True)]
		[System.TimeSpan]
		$TimeSpan
	)

	Process
	{
		$Components			=	New-Object	-TypeName	"$([System.Collections.Generic.List[System.String]])"
		$DecimalSeparator	=	[System.Globalization.CultureInfo]::CurrentCulture.NumberFormat.NumberDecimalSeparator
		$Now				=	[System.DateTime]::Now

		If ($Date -And ($TimeSpan.Days -Gt 0))
		{
			$Origin		=	$Now.Subtract($TimeSpan)
			$Years		=	$Now.Year - $Origin.Year

			While ($Origin.AddYears($Years) -Le $Now)
			{
				++$Years
			}

			$Origin	=	$Origin.AddYears(--$Years)
			
			If ($Years -Gt 0)
			{
				$Components.Add("$($Years) year$(If ($Years -Ne 1) { "s" })")
			}

			$Months = $Now.Month - $Origin.Month
			
			While ($Origin.AddMonths($Months) -Le $Now)
			{
				++$Months
			}

			$Origin	=	$Origin.AddMonths(--$Months)

			If ($Months -Gt 0)
			{
				$Components.Add("$($Months) month$(If ($Months -Ne 1) { "s" })")
			}

			$Days	=	($Now - $Origin).Days

			If ($Days -Gt 0)
			{
				$Components.Add("$($Days) day$(If ($Days -Ne 1) { "s" })")
			}

			$Origin	=	$Origin.AddDays($Days)
		}
		ElseIf (-Not $Time)
		{
			$Components.Add("0 days")
		}

		If ($Time -And ($TimeSpan.TotalMilliseconds -Gt 0))
		{
			If ((-Not $Date) -And ($TimeSpan.Days -Gt 0))
			{
				$Components.Add("$($TimeSpan.Days) day$(If ($TimeSpan.Days -Ne 1) { "s" })")
			}

			If ($TimeSpan.Hours -Gt 0)
			{
				$Components.Add("$($TimeSpan.Hours) hour$(If ($TimeSpan.Hours -Ne 1) { "s" })")
			}

			If ($TimeSpan.Minutes -Gt 0)
			{
				$Components.Add("$($TimeSpan.Minutes) minute$(If ($TimeSpan.Minutes -Ne 1) { "s" })")
			}

			If (($TimeSpan.Milliseconds -Gt 0) -Or ($TimeSpan.Seconds -Gt 0))
			{
				$Format				=	"{0:%s}$(If ($TimeSpan.Milliseconds -Gt 0) { "$($DecimalSeparator){0:FFF}" })"
				$TotalMilliseconds	=	($TimeSpan.Seconds * 1000) + $TimeSpan.Milliseconds

				$Components.Add("$($Format	-F	@($TimeSpan)) second$(If ($TotalMilliseconds -Ne 1000) { "s" })")
			}

			If (($TimeSpan.Milliseconds -Eq 0) -And ($TimeSpan.Seconds -Eq 0))
			{
				$Components.Add("0 seconds")
			}
		}
		ElseIf (-Not $Date)
		{
			$Components.Add("0 seconds")
		}
		
		If ($Components.Count -Gt 1)
		{
			Return 	"$($Components[0 .. ($Components.Count - 2)]	-Join	", ") and $($Components[$Components.Count - 1])"
		}
		Else
		{
			Return 	$Components[0]
		}
	}
}

Export-ModuleMember		-Function	@("Convert-TimeSpan")