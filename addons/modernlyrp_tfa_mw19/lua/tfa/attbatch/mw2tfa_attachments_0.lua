-- oink.industries
-- lua source: addons/modernlyrp_tfa_mw19/lua/tfa/attbatch/mw2tfa_attachments.lua
 
if not TFA_ATTACHMENT_ISUPDATING then
	TFAUpdateAttachments(false)
	return
end

if not MW2TFA or not MW2TFA.Loaded then
	include("autorun/mw2tfa_init.lua")
end

if MW2TFA and MW2TFA.RegisterTFAAttachments then
	MW2TFA.RegisterTFAAttachments()
end

