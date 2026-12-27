--!strict
-- AFTERLIFE | Immutable monetization catalog.
-- Product IDs remain absent until real Creator Hub products and grants are approved.

return table.freeze({
	Version = 1,
	CommerceEnabled = false,
	DeveloperProducts = table.freeze({}),
	GamePasses = table.freeze({}),
})
