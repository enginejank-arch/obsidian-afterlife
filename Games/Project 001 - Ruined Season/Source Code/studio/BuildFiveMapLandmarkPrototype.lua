--!strict
-- RUINED SEASON | Agent 06 landmark silhouette prototype
-- Studio-only, decorative-only visual study. Not production art or gameplay geometry.
-- Run after BuildFiveMapGreyboxes.lua. Replaces only LandmarkPass_PrototypeOnly.
local RunService = game:GetService("RunService")
assert(RunService:IsStudio(), "LandmarkPrototypeStudioOnly")
local root = workspace:FindFirstChild("AfterlifeGreyboxMaps")
assert(root and root:IsA("Folder"), "RunBuildFiveMapGreyboxesFirst")

local C = {
 forest=Color3.fromRGB(52,72,55), moss=Color3.fromRGB(103,116,91), steel=Color3.fromRGB(91,105,101),
 timber=Color3.fromRGB(151,112,73), fair=Color3.fromRGB(78,48,58), canvas=Color3.fromRGB(139,103,83),
 brass=Color3.fromRGB(181,145,91), foundry=Color3.fromRGB(48,56,60), metal=Color3.fromRGB(105,113,111),
 furnace=Color3.fromRGB(150,77,48), valley=Color3.fromRGB(69,86,94), concrete=Color3.fromRGB(121,126,122),
 water=Color3.fromRGB(104,143,151), ridge=Color3.fromRGB(60,76,58), ash=Color3.fromRGB(111,96,78),
 ember=Color3.fromRGB(155,79,48),
}
type Piece = {name:string, offset:Vector3, size:Vector3, material:Enum.Material, color:Color3, rotation:Vector3?}
type Spec = {id:string, pieces:{Piece}}
local S: {[string]:{[string]:Spec}} = {
 HollowForest = {
  HF_FOREST_EDGE={id="HFR_RouteFrame_ForestEdgeWatch",pieces={
   {name="SplitTimberPylon",offset=Vector3.new(-7,7,0),size=Vector3.new(3,14,3),material=Enum.Material.Wood,color=C.timber,rotation=Vector3.new(0,0,-7)},
   {name="Crossbar",offset=Vector3.new(0,12,0),size=Vector3.new(18,2,2),material=Enum.Material.WoodPlanks,color=C.moss},
   {name="TrailCanopy",offset=Vector3.new(6,16,0),size=Vector3.new(15,8,13),material=Enum.Material.Grass,color=C.forest}}},
  HF_FACILITY_EXTERIOR={id="HFR_Landmark_ResearchOutpost",pieces={
   {name="ConcreteCore",offset=Vector3.new(0,8,0),size=Vector3.new(16,16,12),material=Enum.Material.Concrete,color=C.steel},
   {name="RoofLip",offset=Vector3.new(0,16,0),size=Vector3.new(20,2,16),material=Enum.Material.Metal,color=C.foundry},
   {name="AntennaMast",offset=Vector3.new(5,23,-2),size=Vector3.new(2,14,2),material=Enum.Material.Metal,color=C.metal},
   {name="SideButtress",offset=Vector3.new(-10,6,0),size=Vector3.new(3,12,13),material=Enum.Material.Concrete,color=C.moss}}},
  HF_UNDERGROUND_FACILITY={id="HFR_Landmark_ContainmentArch",pieces={
   {name="LeftPier",offset=Vector3.new(-9,7,0),size=Vector3.new(3,14,4),material=Enum.Material.Metal,color=C.foundry},
   {name="RightPier",offset=Vector3.new(9,7,0),size=Vector3.new(3,14,4),material=Enum.Material.Metal,color=C.foundry},
   {name="Header",offset=Vector3.new(0,14,0),size=Vector3.new(22,3,5),material=Enum.Material.Metal,color=C.steel},
   {name="ServiceCabinet",offset=Vector3.new(0,3,7),size=Vector3.new(7,6,3),material=Enum.Material.Metal,color=C.timber}}},
 },
 RookeryFairgrounds = {
  RF_MAIN_GATE={id="RF_Landmark_LastShowGate",pieces={
   {name="GateLeft",offset=Vector3.new(-12,8,0),size=Vector3.new(3,16,3),material=Enum.Material.Wood,color=C.fair},
   {name="GateRight",offset=Vector3.new(12,8,0),size=Vector3.new(3,16,3),material=Enum.Material.Wood,color=C.fair},
   {name="MarqueeBeam",offset=Vector3.new(0,16,0),size=Vector3.new(28,4,4),material=Enum.Material.WoodPlanks,color=C.canvas},
   {name="TicketCrown",offset=Vector3.new(0,21,0),size=Vector3.new(12,3,3),material=Enum.Material.Metal,color=C.brass}}},
  RF_MIRROR_PAVILION={id="RF_Landmark_MirrorPavilion",pieces={
   {name="FacadeLeft",offset=Vector3.new(-9,7,0),size=Vector3.new(2,14,2),material=Enum.Material.Wood,color=C.fair},
   {name="FacadeRight",offset=Vector3.new(9,7,0),size=Vector3.new(2,14,2),material=Enum.Material.Wood,color=C.fair},
   {name="MirrorPanelA",offset=Vector3.new(-4,7,0),size=Vector3.new(5,12,1),material=Enum.Material.Glass,color=C.steel},
   {name="MirrorPanelB",offset=Vector3.new(4,7,0),size=Vector3.new(5,12,1),material=Enum.Material.Glass,color=C.brass},
   {name="BrokenCanopy",offset=Vector3.new(0,15,0),size=Vector3.new(22,2,14),material=Enum.Material.Fabric,color=C.canvas}}},
  RF_CAROUSEL_GRANDSTAND={id="RF_Landmark_CarouselCrown",pieces={
   {name="CenterMast",offset=Vector3.new(0,10,0),size=Vector3.new(3,20,3),material=Enum.Material.Metal,color=C.brass},
   {name="UpperCrown",offset=Vector3.new(0,19,0),size=Vector3.new(20,2,20),material=Enum.Material.WoodPlanks,color=C.fair},
   {name="OuterRim",offset=Vector3.new(0,12,0),size=Vector3.new(26,2,26),material=Enum.Material.Metal,color=C.canvas},
   {name="GrandstandBack",offset=Vector3.new(0,4,-13),size=Vector3.new(24,8,2),material=Enum.Material.Wood,color=C.fair}}},
 },
 AshglassFoundry = {
  AF_FURNACE_HALL={id="AF_Landmark_FurnaceStack",pieces={
   {name="FurnaceBody",offset=Vector3.new(0,9,0),size=Vector3.new(18,18,14),material=Enum.Material.Metal,color=C.foundry},
   {name="HotFace",offset=Vector3.new(0,8,7.2),size=Vector3.new(10,10,1),material=Enum.Material.Basalt,color=C.furnace},
   {name="Stack",offset=Vector3.new(6,24,-2),size=Vector3.new(5,18,5),material=Enum.Material.Metal,color=C.metal},
   {name="StackCap",offset=Vector3.new(6,34,-2),size=Vector3.new(9,2,9),material=Enum.Material.Metal,color=C.foundry}}},
  AF_CASTING_FLOOR={id="AF_Landmark_CastingGantry",pieces={
   {name="GantryLeft",offset=Vector3.new(-12,9,0),size=Vector3.new(3,18,3),material=Enum.Material.Metal,color=C.metal},
   {name="GantryRight",offset=Vector3.new(12,9,0),size=Vector3.new(3,18,3),material=Enum.Material.Metal,color=C.metal},
   {name="GantryBeam",offset=Vector3.new(0,18,0),size=Vector3.new(28,3,4),material=Enum.Material.Metal,color=C.foundry},
   {name="HoistBlock",offset=Vector3.new(3,13,0),size=Vector3.new(5,5,5),material=Enum.Material.Metal,color=C.furnace}}},
  AF_PUMP_COOLING_PLANT={id="AF_Landmark_CoolingTower",pieces={
   {name="TowerBody",offset=Vector3.new(0,8,0),size=Vector3.new(16,16,16),material=Enum.Material.Concrete,color=C.steel},
   {name="UpperCollar",offset=Vector3.new(0,17,0),size=Vector3.new(20,2,20),material=Enum.Material.Metal,color=C.metal},
   {name="PipeRack",offset=Vector3.new(12,8,0),size=Vector3.new(3,16,18),material=Enum.Material.Metal,color=C.foundry},
   {name="ValveHousing",offset=Vector3.new(-10,3,6),size=Vector3.new(5,6,5),material=Enum.Material.Metal,color=C.furnace}}},
 },
 ForgottenValley = {
  FV_CIVIC_EMERGENCY_DISTRICT={id="VAL_Landmark_CivicBeacon",pieces={
   {name="CivicPlinth",offset=Vector3.new(0,2,0),size=Vector3.new(12,4,12),material=Enum.Material.Concrete,color=C.concrete},
   {name="BeaconTower",offset=Vector3.new(0,12,0),size=Vector3.new(5,20,5),material=Enum.Material.Metal,color=C.valley},
   {name="BeaconHead",offset=Vector3.new(0,23,0),size=Vector3.new(9,3,9),material=Enum.Material.Metal,color=C.water},
   {name="NoticeWing",offset=Vector3.new(10,6,0),size=Vector3.new(2,12,8),material=Enum.Material.Concrete,color=C.concrete}}},
  FV_FLOOD_CORRIDOR={id="VAL_Landmark_FloodGate",pieces={
   {name="GateHouseBase",offset=Vector3.new(0,4,0),size=Vector3.new(18,8,14),material=Enum.Material.Concrete,color=C.valley},
   {name="RaisedControlRoom",offset=Vector3.new(0,13,0),size=Vector3.new(13,8,10),material=Enum.Material.Concrete,color=C.concrete},
   {name="Roofline",offset=Vector3.new(0,18,0),size=Vector3.new(17,2,14),material=Enum.Material.Metal,color=C.foundry},
   {name="GateMachineryHousing",offset=Vector3.new(-12,7,0),size=Vector3.new(5,14,5),material=Enum.Material.Metal,color=C.steel},
   {name="PipeRun",offset=Vector3.new(11,6,0),size=Vector3.new(3,12,3),material=Enum.Material.Metal,color=C.water},
   {name="FloodGaugePlate",offset=Vector3.new(8,8,8),size=Vector3.new(2,10,1),material=Enum.Material.Metal,color=C.timber}}},
  FV_UTILITY_DISTRICT={id="VAL_Landmark_PumpStation",pieces={
   {name="PumpHouse",offset=Vector3.new(0,6,0),size=Vector3.new(16,12,12),material=Enum.Material.Concrete,color=C.valley},
   {name="PipeRise",offset=Vector3.new(-8,12,0),size=Vector3.new(3,24,3),material=Enum.Material.Metal,color=C.metal},
   {name="PipeHeader",offset=Vector3.new(0,23,0),size=Vector3.new(20,3,3),material=Enum.Material.Metal,color=C.water},
   {name="FloodBoard",offset=Vector3.new(11,5,8),size=Vector3.new(2,10,1),material=Enum.Material.WoodPlanks,color=C.timber}}},
  FV_MOUNTAIN_EVAC_ROUTE={id="VAL_RouteFrame_HighGroundMarker",pieces={
   {name="StoneBase",offset=Vector3.new(0,2,0),size=Vector3.new(10,4,10),material=Enum.Material.Rock,color=C.concrete},
   {name="RoutePillar",offset=Vector3.new(0,10,0),size=Vector3.new(3,16,3),material=Enum.Material.Metal,color=C.valley},
   {name="DirectionWing",offset=Vector3.new(7,11,0),size=Vector3.new(12,2,3),material=Enum.Material.Metal,color=C.water}}},
 },
 CinderlineRidge = {
  CR_RANGER_STATION={id="CR_Landmark_RangerStation",pieces={
   {name="StationBody",offset=Vector3.new(0,5,0),size=Vector3.new(16,10,12),material=Enum.Material.WoodPlanks,color=C.ridge},
   {name="RoofPlate",offset=Vector3.new(0,11,0),size=Vector3.new(20,2,16),material=Enum.Material.Metal,color=C.ash},
   {name="RadioMast",offset=Vector3.new(5,22,-2),size=Vector3.new(2,22,2),material=Enum.Material.Metal,color=C.metal},
   {name="AntennaCross",offset=Vector3.new(5,29,-2),size=Vector3.new(10,2,2),material=Enum.Material.Metal,color=C.ash}}},
  CR_WATER_TANK_CREEK={id="CR_Landmark_WaterTank",pieces={
   {name="TankBody",offset=Vector3.new(0,8,0),size=Vector3.new(16,16,16),material=Enum.Material.Metal,color=C.metal},
   {name="TankRoof",offset=Vector3.new(0,17,0),size=Vector3.new(18,2,18),material=Enum.Material.Metal,color=C.ridge},
   {name="FeedPipe",offset=Vector3.new(11,5,0),size=Vector3.new(3,10,3),material=Enum.Material.Metal,color=C.water},
   {name="ValveBlock",offset=Vector3.new(-10,3,5),size=Vector3.new(5,6,5),material=Enum.Material.Metal,color=C.ash}}},
  CR_LOOKOUT={id="CR_Landmark_FireLookout",pieces={
   {name="TowerFoot",offset=Vector3.new(0,3,0),size=Vector3.new(12,6,12),material=Enum.Material.Wood,color=C.ridge},
   {name="TowerLegA",offset=Vector3.new(-5,13,-5),size=Vector3.new(2,20,2),material=Enum.Material.Wood,color=C.ash},
   {name="TowerLegB",offset=Vector3.new(5,13,-5),size=Vector3.new(2,20,2),material=Enum.Material.Wood,color=C.ash},
   {name="TowerLegC",offset=Vector3.new(-5,13,5),size=Vector3.new(2,20,2),material=Enum.Material.Wood,color=C.ash},
   {name="TowerLegD",offset=Vector3.new(5,13,5),size=Vector3.new(2,20,2),material=Enum.Material.Wood,color=C.ash},
   {name="LookoutCabin",offset=Vector3.new(0,25,0),size=Vector3.new(13,7,13),material=Enum.Material.WoodPlanks,color=C.ridge},
   {name="LookoutRoof",offset=Vector3.new(0,30,0),size=Vector3.new(17,2,17),material=Enum.Material.Metal,color=C.ash}}},
  CR_NORTH_FIREBREAK={id="CR_Landmark_Firebreak",pieces={
   {name="FirebreakPostA",offset=Vector3.new(-12,4,0),size=Vector3.new(2,8,2),material=Enum.Material.Wood,color=C.ash},
   {name="FirebreakPostB",offset=Vector3.new(0,4,0),size=Vector3.new(2,8,2),material=Enum.Material.Wood,color=C.ash},
   {name="FirebreakPostC",offset=Vector3.new(12,4,0),size=Vector3.new(2,8,2),material=Enum.Material.Wood,color=C.ash},
   {name="FirebreakBeam",offset=Vector3.new(0,8,0),size=Vector3.new(28,2,2),material=Enum.Material.WoodPlanks,color=C.ember}}},
 },
}
local function makeFolder(parent:Instance,name:string):Folder
 local f=Instance.new("Folder"); f.Name=name; f.Parent=parent; return f
end
local function makePart(parent:Instance,spec:Piece,center:Vector3)
 local p=Instance.new("Part"); p.Name=spec.name; p.Anchored=true
 p.CanCollide=false; p.CanTouch=false; p.CanQuery=false; p.CastShadow=false
 p.Size=spec.size
 local r=spec.rotation or Vector3.zero
 p.CFrame=CFrame.new(center+spec.offset)*CFrame.Angles(math.rad(r.X),math.rad(r.Y),math.rad(r.Z))
 p.Material=spec.material; p.Color=spec.color
 p.TopSurface=Enum.SurfaceType.Smooth; p.BottomSurface=Enum.SurfaceType.Smooth
 p:SetAttribute("PrototypeOnly",true); p.Parent=parent
end
local mapCount,landmarkCount,partCount=0,0,0
for _,mapModel in ipairs(root:GetChildren()) do
 if mapModel:IsA("Model") then
  local mapId=mapModel:GetAttribute("MapId"); local specs=S[mapId]
  if specs then
   local old=mapModel:FindFirstChild("LandmarkPass_PrototypeOnly"); if old then old:Destroy() end
   local output=makeFolder(mapModel,"LandmarkPass_PrototypeOnly")
   output:SetAttribute("PrototypeOnly",true); output:SetAttribute("RuntimeReady",false)
   output:SetAttribute("LandmarkPassRevision","Landmark-0.1")
   local regions=mapModel:FindFirstChild("GreyboxRegions")
   assert(regions and regions:IsA("Folder"),"GreyboxRegionsMissing:"..tostring(mapId))
   for regionId,spec in pairs(specs) do
    local region=regions:FindFirstChild(regionId)
    assert(region and region:IsA("Folder"),"LandmarkRegionMissing:"..regionId)
    local volume=region:FindFirstChild("RegionVolume")
    assert(volume and volume:IsA("BasePart"),"LandmarkRegionVolumeMissing:"..regionId)
    local model=Instance.new("Model"); model.Name=spec.id
    model:SetAttribute("PrototypeOnly",true); model:SetAttribute("RuntimeReady",false)
    model:SetAttribute("LandmarkId",spec.id); model:SetAttribute("ModelId",spec.id); model.Parent=output
    local center=volume.Position-Vector3.new(0,22,0)
    for _,piece in ipairs(spec.pieces) do makePart(model,piece,center); partCount+=1 end
    landmarkCount+=1
   end
   mapModel:SetAttribute("LandmarkPassStatus","PrototypeOnly")
   mapModel:SetAttribute("RuntimeReady",false); mapCount+=1
  end
 end
end
assert(mapCount==5,"ExpectedExactlyFiveV1Greyboxes")
print(string.format("[RuinedSeasonLandmarkPrototype] %d landmarks, %d parts across %d maps.",landmarkCount,partCount,mapCount))
print("[RuinedSeasonLandmarkPrototype] Prototype isolation only; no gameplay geometry or production readiness is implied.")
