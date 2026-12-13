-- oink.industries
-- lua source: addons/mrp_admin/lua/mrp_admin/sh_job.lua












local A = MRP_Admin

A.JobCommand = "mrp_staff"

 
A.JobModel = "models/player/gendarme_ami/gendarme_ami.mdl"

 
 
A.JobColor = Color(237, 107, 82)

hook.Add("loadCustomDarkRPItems", "mrp_admin.job", function()
	if A.JobDeclared then return end
	if not DarkRP or not DarkRP.createJob then return end

	A.JobDeclared = true

	if DarkRP.getJobByCommand and DarkRP.getJobByCommand(A.JobCommand) then return end

	DarkRP.createCategory({
		name = "Staff",
		categorises = "jobs",
		startExpanded = false,
		color = A.JobColor,
		canSee = function() return false end,
		sortOrder = 1000,
	})

	TEAM_MRP_STAFF = DarkRP.createJob("Staff", {
		color = A.JobColor,
		model = { A.JobModel },
		 
		 
		 
		mrpUniform = true,
		description = "Membre du staff en service.",
		weapons = {},
		command = A.JobCommand,
		max = 0,
		salary = 0,
		admin = 0,
		vote = false,
		hasLicense = false,
		candemote = false,
		category = "Staff",
		customCheck = function(ply) return ply.MRP_AdminSwitching == true end,
		CustomCheckFailMsg = "Ce métier se prend avec la prise de poste.",
	})
end)

