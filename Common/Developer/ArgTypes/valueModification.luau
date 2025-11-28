return function(registry)
	registry:RegisterType(
		script.Name,
		registry.Cmdr.Util.MakeEnumType(script.Name, {"add", "subtract", "set"})
	)
end
