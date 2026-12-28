--!strict
-- RUINED SEASON | Agent 06 five-map Threat presentation silhouette studies
-- Manual Roblox Studio Command Bar utility. Static, decorative concept proxies only.
-- No Humanoid, scripts, prompts, sounds, hitboxes, hazard bounds or gameplay state.
-- Re-running replaces only ThreatPresentation_PrototypeOnly in the five greyboxes.
local RunService=game:GetService("RunService")
assert(RunService:IsStudio(),"ThreatPresentationStudioOnly")
local root=workspace:FindFirstChild("AfterlifeGreyboxMaps")
assert(root and root:IsA("Folder"),"RunBuildFiveMapGreyboxesFirst")

local palette={
 dark=Color3.fromRGB(34,40,43),mid=Color3.fromRGB(65,72,70),light=Color3.fromRGB(112,121,116),
 brass=Color3.fromRGB(145,115,77),fair=Color3.fromRGB(67,47,53),canvas=Color3.fromRGB(112,82,70),
 steel=Color3.fromRGB(81,91,93),ember=Color3.fromRGB(145,76,48),smoke=Color3.fromRGB(94,101,101),
 storm=Color3.fromRGB(58,72,82),rain=Color3.fromRGB(94,122,132),water=Color3.fromRGB(77,111,119),
}
local MODEL_IDS: {[string]: string} = {
 Warden="CHR_Warden_BaseSilhouette",
 Bellman="CHR_Bellman_BaseSilhouette",
 Breaker="CHR_Breaker_BaseSilhouette",
 Tempest="ENV_Tempest_FieldPresentation",
 Wildfire="ENV_Wildfire_FieldPresentation",
}
local function folder(parent:Instance,name:string):Folder
 local f=Instance.new("Folder"); f.Name=name; f.Parent=parent; return f
end
local function part(parent:Instance,name:string,center:Vector3,size:Vector3,color:Color3,material:Enum.Material?,rotation:Vector3?,transparency:number?,shape:Enum.PartType?)
 local p=Instance.new("Part"); p.Name=name; p.Anchored=true
 p.CanCollide=false; p.CanTouch=false; p.CanQuery=false; p.CastShadow=false
 p.Size=size; local r=rotation or Vector3.zero
 p.CFrame=CFrame.new(center)*CFrame.Angles(math.rad(r.X),math.rad(r.Y),math.rad(r.Z))
 p.Color=color; p.Material=material or Enum.Material.SmoothPlastic; if shape then p.Shape=shape end
 p.Transparency=transparency or 0; p.TopSurface=Enum.SurfaceType.Smooth; p.BottomSurface=Enum.SurfaceType.Smooth
 p:SetAttribute("PrototypeOnly",true); p.Parent=parent; return p
end
local function figure(parent:Instance,center:Vector3,kind:string)
 local model=Instance.new("Model"); model.Name=kind.."SilhouetteStudy"; model:SetAttribute("ModelId",MODEL_IDS[kind]); model:SetAttribute("PrototypeOnly",true)
 model:SetAttribute("RuntimeReady",false); model.Parent=parent
 local function add(n:string,o:Vector3,s:Vector3,c:Color3,rot:Vector3?,shape:Enum.PartType?)
  part(model,n,center+o,s,c,Enum.Material.SmoothPlastic,rot,nil,shape)
 end
 if kind=="Warden" then
  -- Tall, narrow, asymmetrical; no antlers, foliage disguise or permanent glow.
  add("Torso",Vector3.new(0,12,0),Vector3.new(5,12,3),palette.dark)
  add("Head",Vector3.new(0,21,0),Vector3.new(4,5,4),palette.mid)
  add("ShoulderLeft",Vector3.new(-3.5,17,0),Vector3.new(3,3,4),palette.mid,Vector3.new(0,0,-12))
  add("ShoulderRight",Vector3.new(3,16,0),Vector3.new(2.5,2.5,3),palette.dark)
  add("ArmLeft",Vector3.new(-4.2,10,0),Vector3.new(2,12,2),palette.dark,Vector3.new(0,0,7))
  add("ArmRight",Vector3.new(3.6,10,-0.2),Vector3.new(2,10,2),palette.mid,Vector3.new(0,0,-5))
  add("LegLeft",Vector3.new(-1.4,2,0),Vector3.new(2.2,8,2.5),palette.dark)
  add("LegRight",Vector3.new(1.4,2,0),Vector3.new(2.2,8,2.5),palette.mid)
 elseif kind=="Bellman" then
  -- Upright, composed figure with one restrained side-prop silhouette; no clown shorthand.
  add("CoatBody",Vector3.new(0,11,0),Vector3.new(7,13,4),palette.fair)
  add("Head",Vector3.new(0,21,0),Vector3.new(4,5,4),palette.dark)
  add("Collar",Vector3.new(0,17,0),Vector3.new(8,2,4.5),palette.canvas)
  add("ArmLeft",Vector3.new(-4.4,11,0),Vector3.new(2,11,2),palette.fair,Vector3.new(0,0,5))
  add("ArmRight",Vector3.new(4.1,12,0),Vector3.new(2,10,2),palette.dark,Vector3.new(0,0,-8))
  add("TollingBellBody",Vector3.new(6.5,16,0),Vector3.new(2.6,3.2,2.6),palette.brass,Vector3.new(0,0,90),Enum.PartType.Cylinder)
  add("TollingBellFlare",Vector3.new(6.5,14.4,0),Vector3.new(3.6,1.2,3.6),palette.brass,Vector3.new(0,0,90),Enum.PartType.Cylinder)
  add("TollingBellCrown",Vector3.new(6.5,18,0),Vector3.new(1.5,1.1,1.5),palette.light)
  add("LegLeft",Vector3.new(-1.8,2,0),Vector3.new(2.5,8,3),palette.dark)
  add("LegRight",Vector3.new(1.8,2,0),Vector3.new(2.5,8,3),palette.fair)
 elseif kind=="Breaker" then
  -- Broad, top-heavy physical anatomy; keep head visible and feet planted.
  add("LowerBody",Vector3.new(0,5,0),Vector3.new(9,9,7),palette.dark)
  add("Torso",Vector3.new(0,14,0),Vector3.new(13,12,7),palette.mid)
  add("Head",Vector3.new(0,23,0),Vector3.new(5,5,5),palette.dark)
  add("ShoulderLeft",Vector3.new(-8,17,0),Vector3.new(5,6,7),palette.steel)
  add("ShoulderRight",Vector3.new(8,17,0),Vector3.new(5,6,7),palette.steel)
  add("ArmLeft",Vector3.new(-8,9,0),Vector3.new(4,11,4),palette.dark,Vector3.new(0,0,5))
  add("ArmRight",Vector3.new(8,9,0),Vector3.new(4,11,4),palette.dark,Vector3.new(0,0,-5))
  add("LegLeft",Vector3.new(-3,1,0),Vector3.new(4,7,5),palette.dark)
  add("LegRight",Vector3.new(3,1,0),Vector3.new(4,7,5),palette.mid)
  add("ChestPlate",Vector3.new(0,14,3.8),Vector3.new(5,5,0.6),palette.ember,Enum.Material.SmoothPlastic)
 end
 return model
end
local function environmentalStudy(parent:Instance,center:Vector3,kind:string)
 local model=Instance.new("Model"); model.Name=kind.."FieldStudy"
 model:SetAttribute("ModelId",MODEL_IDS[kind]); model:SetAttribute("PrototypeOnly",true); model:SetAttribute("RuntimeReady",false); model.Parent=parent
 if kind=="Tempest" then
  -- Abstract storm-front layers; not a live hazard boundary or safe-zone indicator.
  part(model,"CloudLayerUpper",center+Vector3.new(0,34,-8),Vector3.new(46,7,18),palette.storm,Enum.Material.SmoothPlastic,nil,0.12)
  part(model,"CloudLayerLower",center+Vector3.new(8,28,5),Vector3.new(38,6,17),palette.dark,Enum.Material.SmoothPlastic,nil,0.18)
  part(model,"WindBandA",center+Vector3.new(-2,21,10),Vector3.new(34,1,3),palette.rain,Enum.Material.SmoothPlastic,Vector3.new(0,0,-8),0.15)
  part(model,"WindBandB",center+Vector3.new(5,18,12),Vector3.new(26,1,2),palette.water,Enum.Material.SmoothPlastic,Vector3.new(0,0,-5),0.2)
  part(model,"RainCurtainA",center+Vector3.new(-10,12,14),Vector3.new(1,18,2),palette.rain,Enum.Material.SmoothPlastic,Vector3.new(0,0,8),0.35)
  part(model,"RainCurtainB",center+Vector3.new(1,12,14),Vector3.new(1,18,2),palette.rain,Enum.Material.SmoothPlastic,Vector3.new(0,0,8),0.35)
  part(model,"RainCurtainC",center+Vector3.new(12,12,14),Vector3.new(1,18,2),palette.rain,Enum.Material.SmoothPlastic,Vector3.new(0,0,8),0.35)
 else
  -- Low, directional front and smoke layers; not a live fireline or damage volume.
  part(model,"GroundFront",center+Vector3.new(0,2,0),Vector3.new(42,2,8),palette.ember,Enum.Material.SmoothPlastic,nil,0.1)
  part(model,"FlameMassA",center+Vector3.new(-13,8,0),Vector3.new(5,14,4),palette.ember)
  part(model,"FlameMassB",center+Vector3.new(-3,10,1),Vector3.new(6,18,4),palette.brass)
  part(model,"FlameMassC",center+Vector3.new(9,7,-1),Vector3.new(5,12,4),palette.ember)
  part(model,"SmokeLayerA",center+Vector3.new(-6,21,-2),Vector3.new(20,8,12),palette.smoke,Enum.Material.SmoothPlastic,nil,0.35)
  part(model,"SmokeLayerB",center+Vector3.new(10,27,-5),Vector3.new(24,7,14),palette.dark,Enum.Material.SmoothPlastic,nil,0.42)
  part(model,"WindVectorBand",center+Vector3.new(7,15,8),Vector3.new(32,1,3),palette.mid,Enum.Material.SmoothPlastic,Vector3.new(0,0,-10),0.18)
 end
end
local CONFIG={
 HollowForest={region="HF_DEEP_WOODLAND",kind="Warden"},
 RookeryFairgrounds={region="RF_MIDWAY",kind="Bellman"},
 AshglassFoundry={region="AF_FURNACE_HALL",kind="Breaker"},
 ForgottenValley={region="FV_FLOOD_CORRIDOR",kind="Tempest"},
 CinderlineRidge={region="CR_RIDGE_ROAD",kind="Wildfire"},
}
local mapCount=0
for _,mapModel in ipairs(root:GetChildren()) do
 if mapModel:IsA("Model") then
  local mapId=mapModel:GetAttribute("MapId"); local config=CONFIG[mapId]
  if config then
   local old=mapModel:FindFirstChild("ThreatPresentation_PrototypeOnly"); if old then old:Destroy() end
   local output=folder(mapModel,"ThreatPresentation_PrototypeOnly")
   output:SetAttribute("PrototypeOnly",true); output:SetAttribute("RuntimeReady",false)
   output:SetAttribute("PresentationRevision","ThreatPresentation-0.1")
   local regions=mapModel:FindFirstChild("GreyboxRegions")
   assert(regions and regions:IsA("Folder"),"GreyboxRegionsMissing:"..tostring(mapId))
   local region=regions:FindFirstChild(config.region)
   assert(region and region:IsA("Folder"),"PresentationRegionMissing:"..config.region)
   local volume=region:FindFirstChild("RegionVolume")
   assert(volume and volume:IsA("BasePart"),"PresentationVolumeMissing:"..config.region)
   local center=volume.Position-Vector3.new(0,22,0)
   if config.kind=="Tempest" or config.kind=="Wildfire" then
    environmentalStudy(output,center,config.kind)
   else
    figure(output,center,config.kind)
   end
   mapModel:SetAttribute("ThreatPresentationStatus","PrototypeOnly")
   mapModel:SetAttribute("RuntimeReady",false)
   mapCount+=1
  end
 end
end
assert(mapCount==5,"ExpectedExactlyFiveV1Greyboxes")
print(string.format("[RuinedSeasonThreatPresentation] Built five static presentation studies across %d maps.",mapCount))
print("[RuinedSeasonThreatPresentation] No humanoids, hitboxes, gameplay state, hazard bounds or runtime readiness are created.")
