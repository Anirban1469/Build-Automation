{
	ExcludeRules = @( "PSUseDeclaredVarsMoreThanAssignments" )
	PSUseCompatibleCmdlets =
	{
		Compatibility = @("desktop-2.0-windows", "core-6.1.0-linux", "core-6.1.0-macos")
	}
	Severity = @( "Error", "Information", "Warning" )
}