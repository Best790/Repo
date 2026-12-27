-- Aero Universal Dumper 1.0.0 | client snapshot | no external dependencies
-- Does not call remotes, teleport, load external code, or execute dumped scripts.
local VERSION = '1.0.0'
local function buildEngine(api)
    local E = {}
    local groups = {
        {'BasePart','CFrame Size Color Material MaterialVariant Transparency Reflectance Anchored CanCollide CanTouch CanQuery CastShadow Massless RootPriority CollisionGroup'},
        {'Part','Shape'}, {'SpawnLocation','Neutral TeamColor Enabled Duration'},
        {'Model','PrimaryPart'}, {'MeshPart','MeshId TextureID DoubleSided RenderFidelity CollisionFidelity'},
        {'SpecialMesh','MeshId TextureId MeshType Scale Offset VertexColor'},
        {'Decal','Texture Color3 Transparency Face ZIndex'}, {'Texture','StudsPerTileU StudsPerTileV OffsetStudsU OffsetStudsV'},
        {'Attachment','CFrame Visible'}, {'JointInstance','Part0 Part1 C0 C1 Enabled'},
        {'WeldConstraint','Part0 Part1 Enabled'}, {'Constraint','Attachment0 Attachment1 Enabled Visible Color'},
        {'Beam','Attachment0 Attachment1 Color Transparency Width0 Width1 Texture TextureLength TextureSpeed Segments FaceCamera Enabled'},
        {'Trail','Attachment0 Attachment1 Color Transparency Lifetime MinLength Texture TextureLength FaceCamera Enabled'},
        {'ParticleEmitter','Color Transparency Size Texture Rate Lifetime Speed Rotation RotSpeed SpreadAngle Acceleration Drag Enabled LightEmission'},
        {'GuiObject','Size Position AnchorPoint Rotation Visible BackgroundColor3 BackgroundTransparency BorderColor3 BorderSizePixel LayoutOrder ZIndex AutomaticSize ClipsDescendants'},
        {'LayerCollector','Enabled ZIndexBehavior ResetOnSpawn'}, {'ScreenGui','DisplayOrder IgnoreGuiInset'},
        {'BillboardGui','Adornee Size StudsOffset AlwaysOnTop MaxDistance'}, {'SurfaceGui','Adornee Face CanvasSize AlwaysOnTop PixelsPerStud'},
        {'TextLabel','Text TextColor3 TextTransparency TextSize Font RichText TextScaled TextWrapped TextXAlignment TextYAlignment TextStrokeColor3 TextStrokeTransparency'},
        {'TextButton','Text TextColor3 TextTransparency TextSize Font RichText TextScaled TextWrapped TextXAlignment TextYAlignment AutoButtonColor'},
        {'TextBox','Text PlaceholderText PlaceholderColor3 TextColor3 TextSize Font TextWrapped ClearTextOnFocus MultiLine'},
        {'ImageLabel','Image ImageColor3 ImageTransparency ImageRectOffset ImageRectSize ScaleType SliceCenter SliceScale TileSize'},
        {'ImageButton','Image ImageColor3 ImageTransparency ImageRectOffset ImageRectSize ScaleType SliceCenter SliceScale AutoButtonColor'},
        {'ScrollingFrame','CanvasSize AutomaticCanvasSize CanvasPosition ScrollBarThickness ScrollingDirection ScrollingEnabled'},
        {'UIListLayout','FillDirection HorizontalAlignment VerticalAlignment SortOrder Padding'},
        {'UIGridLayout','CellSize CellPadding FillDirection HorizontalAlignment VerticalAlignment SortOrder'},
        {'UICorner','CornerRadius'}, {'UIStroke','Color Transparency Thickness ApplyStrokeMode LineJoinMode Enabled'},
        {'UIPadding','PaddingTop PaddingBottom PaddingLeft PaddingRight'}, {'UIScale','Scale'},
        {'UIGradient','Color Transparency Rotation Offset Enabled'}, {'UIAspectRatioConstraint','AspectRatio DominantAxis AspectType'},
        {'UISizeConstraint','MinSize MaxSize'}, {'UITextSizeConstraint','MinTextSize MaxTextSize'},
        {'ValueBase','Value'}, {'Camera','CFrame Focus FieldOfView FieldOfViewMode CameraType'},
        {'Humanoid','Health MaxHealth WalkSpeed JumpPower JumpHeight UseJumpPower HipHeight AutoRotate RigType DisplayName'},
        {'Tool','Grip RequiresHandle CanBeDropped Enabled ToolTip TextureId'},
        {'Shirt','ShirtTemplate'}, {'Pants','PantsTemplate'}, {'ShirtGraphic','Graphic'},
        {'BodyColors','HeadColor3 TorsoColor3 LeftArmColor3 RightArmColor3 LeftLegColor3 RightLegColor3'},
        {'Accessory','AttachmentPoint AccessoryType'}, {'Animation','AnimationId'},
        {'Lighting','Ambient OutdoorAmbient Brightness ClockTime GeographicLatitude GlobalShadows ExposureCompensation FogColor FogStart FogEnd EnvironmentDiffuseScale EnvironmentSpecularScale'},
        {'Workspace','Gravity FallenPartsDestroyHeight StreamingEnabled'},
        {'Sky','SkyboxBk SkyboxDn SkyboxFt SkyboxLf SkyboxRt SkyboxUp CelestialBodiesShown StarCount SunAngularSize MoonAngularSize SunTextureId MoonTextureId'},
        {'Atmosphere','Density Offset Color Decay Glare Haze'},
        {'BloomEffect','Enabled Intensity Size Threshold'}, {'BlurEffect','Enabled Size'},
        {'ColorCorrectionEffect','Enabled Brightness Contrast Saturation TintColor'},
        {'DepthOfFieldEffect','Enabled FarIntensity FocusDistance InFocusRadius NearIntensity'},
        {'SunRaysEffect','Enabled Intensity Spread'},
        {'PointLight','Enabled Brightness Color Shadows Range'}, {'SpotLight','Enabled Brightness Color Shadows Range Angle Face'},
        {'SurfaceLight','Enabled Brightness Color Shadows Range Angle Face'},
        {'Team','TeamColor AutoAssignable'}, {'ProximityPrompt','ActionText ObjectText Enabled HoldDuration MaxActivationDistance RequiresLineOfSight KeyboardKeyCode GamepadKeyCode'},
        {'ClickDetector','MaxActivationDistance CursorIcon'},
    }
    local services = {'Workspace','ReplicatedStorage','ReplicatedFirst','Players','StarterGui','StarterPack','StarterPlayer','Lighting','MaterialService','Teams','TextChatService','LocalizationService'}
    local serviceSet = {}; for _,n in ipairs(services) do serviceSet[n]=true end
    local content = {}; for p in ('MeshId TextureID TextureId Texture Image ShirtTemplate PantsTemplate Graphic AnimationId SkyboxBk SkyboxDn SkyboxFt SkyboxLf SkyboxRt SkyboxUp SunTextureId MoonTextureId CursorIcon'):gmatch('%S+') do content[p]=true end
    local intProps = {}; for p in ('BorderSizePixel LayoutOrder ZIndex DisplayOrder Segments RootPriority StarCount MaxTextSize MinTextSize'):gmatch('%S+') do intProps[p]=true end
    local blocked = {CoreGui=true,CorePackages=true,RobloxReplicatedStorage=true,Sound=true,SoundGroup=true,AudioPlayer=true,SoundService=true,CoreScript=true,ScriptContext=true,LogService=true,NetworkClient=true,NetworkServer=true,UserInputService=true,RunService=true,Stats=true}
    local function safe(f,...) local ok,v=pcall(f,...); if ok then return v end end
    local function isA(o,c) return safe(function() return o:IsA(c) end)==true end
    local function esc(s)
        return (tostring(s):gsub('[%z\1-\8\11\12\14-\31]',''):gsub('&','&amp;'):gsub('<','&lt;'):gsub('>','&gt;'):gsub('"','&quot;'):gsub("'",'&apos;'))
    end
    local function num(n) if n~=n then return 'NAN' elseif n==math.huge then return 'INF' elseif n==-math.huge then return '-INF' end return string.format('%.17g',n) end
    local function tag(t,n,v) return '<'..t..' name="'..esc(n)..'">'..v..'</'..t..'>' end
    local function fields(names,values) local r={}; for i,n in ipairs(names) do r[i]='<'..n..'>'..num(values[i])..'</'..n..'>' end return table.concat(r) end
    function E.encode(n,v,ids)
        local t=api.typeof(v)
        if n=='Color3uint8' and t=='Color3' then return tag('Color3uint8','Color3uint8',tostring(math.floor(v.R*255+.5)*65536+math.floor(v.G*255+.5)*256+math.floor(v.B*255+.5))),{type=t,value={v.R,v.G,v.B}} end
        if t=='string' then return tag(content[n] and 'ContentId' or 'string',n,content[n] and ('<url>'..esc(v)..'</url>') or esc(v)),v end
        if t=='boolean' then return tag('bool',n,tostring(v)),v end
        if t=='number' then return tag(intProps[n] and 'int' or 'double',n,num(v)), (v==v and math.abs(v)~=math.huge) and v or tostring(v) end
        if t=='Instance' then return tag('Ref',n,ids[v] or 'null'),{type=t,ref=ids[v] or false,path=safe(function() return v:GetFullName() end)} end
        if t=='EnumItem' then return tag('token',n,tostring(v.Value)),{type=t,value=v.Value,name=tostring(v)} end
        if t=='BrickColor' then return tag('int',n,tostring(v.Number)),{type=t,value=v.Number} end
        local a,body,kind
        if t=='Vector3' then a={v.X,v.Y,v.Z}; body=fields({'X','Y','Z'},a); kind=t
        elseif t=='Vector2' then a={v.X,v.Y}; body=fields({'X','Y'},a); kind=t
        elseif t=='Color3' then a={v.R,v.G,v.B}; body=fields({'R','G','B'},a); kind=t
        elseif t=='CFrame' then a={v:GetComponents()}; body=fields({'X','Y','Z','R00','R01','R02','R10','R11','R12','R20','R21','R22'},a); kind='CoordinateFrame'
        elseif t=='UDim' then a={v.Scale,v.Offset}; body=fields({'S','O'},a); kind=t
        elseif t=='UDim2' then a={v.X.Scale,v.X.Offset,v.Y.Scale,v.Y.Offset}; body=fields({'XS','XO','YS','YO'},a); kind=t
        elseif t=='NumberRange' then a={v.Min,v.Max}; body=num(v.Min)..' '..num(v.Max); kind=t
        elseif t=='Rect' then a={v.Min.X,v.Min.Y,v.Max.X,v.Max.Y}; body='<min>'..fields({'X','Y'},{a[1],a[2]})..'</min><max>'..fields({'X','Y'},{a[3],a[4]})..'</max>'; kind='Rect2D'
        elseif t=='NumberSequence' or t=='ColorSequence' then
            a={}; local parts={}
            for _,k in ipairs(v.Keypoints) do
                local row=t=='NumberSequence' and {k.Time,k.Value,k.Envelope} or {k.Time,k.Value.R,k.Value.G,k.Value.B,0}
                a[#a+1]=row; for _,x in ipairs(row) do parts[#parts+1]=num(x) end
            end
            body=table.concat(parts,' ')..' '; kind=t
        else return nil,{type=t,value=tostring(v)} end
        return tag(kind,n,body),{type=t,value=a}
    end
    local function source(o,cfg,state)
        if not cfg.sources then return nil,'disabled' end
        local s=safe(function() return o.Source end)
        if type(s)=='string' and #s>0 then return s,'readable' end
        if not api.decompile or not cfg.decompile then return nil,'unavailable' end
        if state.decompilerStopped then return nil,'decompiler_stopped_after_timeout' end
        local result={done=false}
        api.spawn(function() local ok,v=pcall(api.decompile,o); result.ok=ok; result.value=v; result.done=true end)
        local deadline=api.clock()+cfg.decompileTimeout
        while not result.done do
            if api.clock()>=deadline or state.cancel() then state.decompilerStopped=true; return nil,'timeout_or_cancelled' end
            api.wait()
        end
        if result.ok and type(result.value)=='string' and #result.value>0 then return result.value,'decompiled' end
        return nil,'decompile_failed'
    end
    function E.run(cfg,notify,cancel)
        assert(api.writefile and api.makefolder,'Нужны writefile и makefolder')
        notify=notify or function() end; cancel=cancel or function() return false end
        local started=api.clock()
        local dir=cfg.output
        api.makefolder(dir)
        api.makefolder(dir..'/scripts')
        local report={version=VERSION,placeId=tostring(api.game.PlaceId),gameId=tostring(api.game.GameId),jobId=api.game.JobId,placeVersion=api.game.PlaceVersion,mode=cfg.mode,filter=cfg.filter,
            status='collecting',objects=0,scripts=0,sources=0,sourceBytes=0,skipped=0,errors=0,unsupportedProperties=0,unreadableProperties=0,fallbackClasses=0,missingReferences=0,
            limitations={'Client-visible snapshot only; not a server backup.','Unloaded streaming regions are absent.','Terrain voxels, CSG unions and binary mesh data are not reconstructed.','Only listed readable properties are exported; attributes and tags are metadata.','Audio instances are excluded. Script and LocalScript are disabled in XML.','Mesh and texture asset references may require access permission in Studio.'},propertyGroups=groups}
        local function json(v) return api.json(v) end
        local function checkpoint() api.writefile(dir..'/manifest.json',json(report)) end
        checkpoint()
        local nodes,ids,roots,seen={},{},{},{}
        local stack={}
        local rootObjects
        if cfg.mode~='map' then rootObjects=safe(function() return api.game:GetChildren() end) end
        if not rootObjects then
            rootObjects={}
            local names=cfg.mode=='map' and {'Workspace','Lighting','MaterialService'} or services
            for _,name in ipairs(names) do local o=safe(function() return api.game:GetService(name) end); if o then rootObjects[#rootObjects+1]=o end end
        end
        report.excludedClasses=blocked
        for i=#rootObjects,1,-1 do stack[#stack+1]={o=rootObjects[i],parent=0} end
        local filter=(cfg.filter or ''):lower()
        while #stack>0 do
            if cancel() then report.cancelled=true; break end
            if cfg.objectLimit>0 and #nodes>=cfg.objectLimit then report.limit='objects'; break end
            local entry=table.remove(stack); local o=entry.o
            if not seen[o] then
                seen[o]=true
                local class=safe(function() return o.ClassName end)
                local skip=not class or blocked[class] or o==api.gui
                if skip then report.skipped=report.skipped+1 else
                    local path=safe(function() return o:GetFullName() end) or '?'
                    local matched=filter=='' or path:lower():find(filter,1,true)~=nil
                    local scriptObject=isA(o,'LuaSourceContainer')
                    local include=(cfg.mode~='scripts' or scriptObject) and matched
                    -- Ancestors are kept in all modes, even when they do not match the filter.
                    local id=#nodes+1; ids[o]='RBX'..id
                    local node={o=o,id=id,parent=entry.parent,class=class,path=path,name=safe(function() return o.Name end) or class,include=include,script=scriptObject,children={}}
                    nodes[id]=node
                    if entry.parent==0 then roots[#roots+1]=id else nodes[entry.parent].children[#nodes[entry.parent].children+1]=id end
                    local children=safe(function() return o:GetChildren() end)
                    if children then for j=#children,1,-1 do stack[#stack+1]={o=children[j],parent=id} end else report.errors=report.errors+1 end
                    if id%100==0 then notify('Сбор объектов',id,path,report); api.wait() end
                end
            end
        end
        -- Prune unmatched leaves without losing parent hierarchy.
        for i=#nodes,1,-1 do local n=nodes[i]; n.keep=n.include; for _,j in ipairs(n.children) do if nodes[j].keep then n.keep=true; break end end end
        for _,n in ipairs(nodes) do if not n.keep then ids[n.o]=nil end end
        report.discovered=#nodes
        report.options={objectLimit=cfg.objectLimit,decompile=cfg.decompile,decompileTimeout=cfg.decompileTimeout,sourceLimitBytes=cfg.sourceLimitBytes,totalSourceLimitBytes=cfg.totalSourceLimitBytes}
        report.status='exporting'; checkpoint()
        local xmlPath=dir..'/place.rbxlx'
        local xmlParts,xmlBytes={},0
        local pending,pendingBytes={},0
        local function flushXML()
            if #pending>0 then api.appendfile(xmlPath,table.concat(pending)); pending={}; pendingBytes=0 end
        end
        api.writefile(xmlPath,'<roblox version="4"><External>null</External><External>nil</External>\n')
        local function emit(s)
            if api.appendfile then
                pending[#pending+1]=s; pendingBytes=pendingBytes+#s
                if pendingBytes>=256*1024 then flushXML() end
            else
                xmlBytes=xmlBytes+#s
                assert(xmlBytes<=cfg.fallbackBufferBytes,'Нет appendfile, превышен лимит XML-буфера')
                xmlParts[#xmlParts+1]=s
            end
        end
        local jsonRows,partNo={},0
        local function flushRows()
            if #jsonRows==0 then return end
            partNo=partNo+1; api.writefile(dir..'/objects_'..string.format('%05d',partNo)..'.json',json(jsonRows)); jsonRows={}
        end
        local state={cancel=cancel}; local classCache={}
        local function exportClass(c)
            if serviceSet[c] or c=='Terrain' or c=='Camera' then return c end
            if classCache[c] then return classCache[c] end
            local obj=safe(function() return api.new(c) end)
            local result=obj and c or 'Folder'
            if obj then safe(function() obj:Destroy() end) end
            classCache[c]=result; return result
        end
        local function properties(n)
            local outClass=exportClass(n.class)
            if not n.include then outClass=serviceSet[n.class] and n.class or 'Folder' end
            local r={id=ids[n.o],parent=n.parent~=0 and ids[nodes[n.parent].o] or false,class=n.class,exportClass=outClass,path=n.path,name=n.name,properties={},attributes={},tags={},unreadableProperties={}}
            if outClass~=n.class then report.fallbackClasses=report.fallbackClasses+1 end
            local x={tag('string','Name',esc(n.name))}
            if n.include then
                local already={Name=true,Source=true,Disabled=true}
                for _,g in ipairs(groups) do if isA(n.o,g[1]) then
                    for p in g[2]:gmatch('%S+') do if not already[p] then
                        already[p]=true
                        local ok,v=pcall(function() return n.o[p] end)
                        if ok and v~=nil then
                            local xmlName=(p=='Color' and isA(n.o,'BasePart')) and 'Color3uint8' or p
                            local good,encoded,meta=pcall(E.encode,xmlName,v,ids)
                            if good then
                                r.properties[p]=meta
                                if encoded then x[#x+1]=encoded else report.unsupportedProperties=report.unsupportedProperties+1 end
                                if api.typeof(v)=='Instance' and not ids[v] then report.missingReferences=report.missingReferences+1 end
                            else report.errors=report.errors+1 end
                        elseif not ok then
                            report.unreadableProperties=report.unreadableProperties+1; r.unreadableProperties[#r.unreadableProperties+1]=p
                        end
                    end end
                end end
                local attrs=safe(function() return n.o:GetAttributes() end) or {}
                for k,v in pairs(attrs) do local ok,_,meta=pcall(E.encode,k,v,ids); r.attributes[k]=ok and meta or {error=true} end
                r.tags=safe(function() return api.tags(n.o) end) or {}
                if n.script then
                    report.scripts=report.scripts+1
                    r.originalDisabled=safe(function() return n.o.Disabled end)
                    local s,status=source(n.o,cfg,state)
                    if s and #s>cfg.sourceLimitBytes then s=nil; status='source_size_limit' end
                    if s and report.sourceBytes+#s>cfg.totalSourceLimitBytes then s=nil; status='total_source_size_limit' end
                    r.sourceStatus=status
                    if s then
                        local fn=string.format('scripts/%07d.lua',n.id)
                        api.writefile(dir..'/'..fn,s); r.sourceFile=fn
                        report.sources=report.sources+1; report.sourceBytes=report.sourceBytes+#s
                        x[#x+1]=tag('ProtectedString','Source',esc(s))
                    else x[#x+1]=tag('ProtectedString','Source','-- Source unavailable. See manifest and object metadata.') end
                    if n.class=='Script' or n.class=='LocalScript' then x[#x+1]=tag('bool','Disabled','true') end
                end
            end
            report.objects=report.objects+1
            jsonRows[#jsonRows+1]=r
            if #jsonRows>=cfg.metadataChunk then flushRows() end
            return '<Item class="'..esc(outClass)..'" referent="'..ids[n.o]..'"><Properties>'..table.concat(x)..'</Properties>\n'
        end
        local cancelledDuringExport=false
        local traverse={}
        for i=#roots,1,-1 do traverse[#traverse+1]={id=roots[i]} end
        while #traverse>0 do
            local step=table.remove(traverse)
            if step.close then emit('</Item>\n') else
                local n=nodes[step.id]
                if n.keep then
                    if cancel() then cancelledDuringExport=true end
                    -- On stop, finish structural export of the captured snapshot, skipping decompilation.
                    if cancelledDuringExport then cfg.decompile=false; cfg.sources=false end
                    emit(properties(n)); traverse[#traverse+1]={close=true}
                    for j=#n.children,1,-1 do traverse[#traverse+1]={id=n.children[j]} end
                    if report.objects%40==0 then notify(cancelledDuringExport and 'Завершение файлов' or 'Экспорт',report.objects,n.path,report); api.wait() end
                    if report.objects%200==0 then if api.appendfile then flushXML() end; checkpoint() end
                end
            end
        end
        emit('</roblox>')
        if api.appendfile then flushXML() end
        if not api.appendfile then api.writefile(xmlPath,'<roblox version="4"><External>null</External><External>nil</External>\n'..table.concat(xmlParts)) end
        flushRows()
        report.metadataChunks=partNo
        report.cancelled=report.cancelled or cancelledDuringExport or false
        report.elapsedSeconds=api.clock()-started
        report.status=(report.cancelled or report.limit) and 'partial' or 'complete_client_snapshot'
        checkpoint()
        notify('Готово',report.objects,dir,report)
        return report
    end
    return E
end
-- ENGINE_END
local Players=game:GetService('Players')
local UIS=game:GetService('UserInputService')
local Http=game:GetService('HttpService')
local Collection=game:GetService('CollectionService')
local env=(getgenv and getgenv()) or _G
local key='AeroUniversalDumper_1'
if env[key] and env[key].show then env[key].show(); return end
local me=Players.LocalPlayer
assert(me,'Запускай на клиенте после загрузки плейса')
local parent=me:WaitForChild('PlayerGui')
local function capability(name) local v=env[name] or _G[name]; if type(v)=='function' then return v end end
local fs={writefile=capability('writefile'),appendfile=capability('appendfile'),makefolder=capability('makefolder'),decompile=capability('decompile'),clipboard=capability('setclipboard') or capability('toclipboard')}
local C={bg=Color3.fromRGB(13,18,29),panel=Color3.fromRGB(21,29,44),line=Color3.fromRGB(42,57,77),accent=Color3.fromRGB(47,218,193),text=Color3.fromRGB(235,242,251),muted=Color3.fromRGB(146,166,187),red=Color3.fromRGB(245,104,122)}
local gui=Instance.new('ScreenGui'); gui.Name='AeroUniversalDumper'; gui.ResetOnSpawn=false; gui.DisplayOrder=199; gui.ZIndexBehavior=Enum.ZIndexBehavior.Sibling; gui.Parent=parent
local connections={}; local alive=true; local busy=false; local stopped=false; local closeAfter=false; local output=''; local mode='full'; local decompileEnabled=true
local function connect(sig,f) connections[#connections+1]=sig:Connect(f) end
local function make(class,props,p) local x=Instance.new(class); for k,v in pairs(props) do x[k]=v end; x.Parent=p; return x end
local function corner(x,r) make('UICorner',{CornerRadius=UDim.new(0,r or 12)},x) end
local function label(p,text,pos,size,color,font)
    return make('TextLabel',{Text=text,Position=pos,Size=size,BackgroundTransparency=1,TextColor3=color or C.text,TextSize=14,Font=font or Enum.Font.Gotham,TextXAlignment=Enum.TextXAlignment.Left,TextWrapped=true},p)
end
local function button(p,text,pos,size,color)
    local b=make('TextButton',{Text=text,Position=pos,Size=size,BackgroundColor3=color or C.panel,TextColor3=C.text,TextSize=14,Font=Enum.Font.GothamSemibold,AutoButtonColor=true,BorderSizePixel=0},p); corner(b,9); return b
end
local function box(p,text,y)
    local b=make('TextBox',{Text=text,Position=UDim2.new(0,14,0,y),Size=UDim2.new(1,-28,0,38),BackgroundColor3=C.bg,TextColor3=C.text,PlaceholderColor3=C.muted,TextSize=13,Font=Enum.Font.Code,ClearTextOnFocus=false,BorderSizePixel=0,TextXAlignment=Enum.TextXAlignment.Left},p)
    make('UIPadding',{PaddingLeft=UDim.new(0,12),PaddingRight=UDim.new(0,12)},b); corner(b,8); return b
end
local panel=make('Frame',{Size=UDim2.fromOffset(510,510),AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.5,.5),BackgroundColor3=C.bg,BorderSizePixel=0,Active=true},gui); corner(panel,17)
make('UIStroke',{Color=C.line,Thickness=1},panel)
local scale=make('UIScale',{Scale=1},panel)
local top=make('Frame',{Size=UDim2.new(1,0,0,72),BackgroundTransparency=1,Active=true},panel)
label(top,'AERO',UDim2.fromOffset(18,8),UDim2.fromOffset(90,25),C.accent,Enum.Font.GothamBold).TextSize=23
label(top,'UNIVERSAL DUMPER',UDim2.fromOffset(106,11),UDim2.fromOffset(250,22),C.text,Enum.Font.GothamBold)
label(top,'Клиентский снимок  /  v'..VERSION,UDim2.fromOffset(18,39),UDim2.new(1,-120,0,20),C.muted).TextSize=12
local mini=button(top,'−',UDim2.new(1,-82,0,13),UDim2.fromOffset(30,30))
local close=button(top,'×',UDim2.new(1,-44,0,13),UDim2.fromOffset(30,30))
local body=make('ScrollingFrame',{Position=UDim2.fromOffset(0,72),Size=UDim2.new(1,0,1,-240),CanvasSize=UDim2.fromOffset(0,448),BackgroundTransparency=1,BorderSizePixel=0,ScrollBarThickness=3,ScrollBarImageColor3=C.accent},panel)
label(body,'РЕЖИМ',UDim2.fromOffset(16,0),UDim2.fromOffset(250,21),C.muted).TextSize=11
local modes={}
for i,entry in ipairs({{'full','Весь клиент'},{'map','Карта'},{'scripts','Скрипты'}}) do
    local b=button(body,entry[2],UDim2.new((i-1)/3,14,0,25),UDim2.new(1/3,-19,0,38)); modes[entry[1]]=b
    connect(b.Activated,function() if busy then return end; mode=entry[1]; for k,v in pairs(modes) do v.BackgroundColor3=k==mode and Color3.fromRGB(27,104,98) or C.panel end end)
end
modes.full.BackgroundColor3=Color3.fromRGB(27,104,98)
label(body,'Фильтр пути  ·  пусто = всё доступное',UDim2.fromOffset(16,72),UDim2.new(1,-32,0,22),C.muted)
local filter=box(body,'',97); filter.PlaceholderText='Например Workspace.Map'
local dc=button(body,'Декомпиляция  ·  ВКЛ',UDim2.fromOffset(14,145),UDim2.new(1,-28,0,36))
connect(dc.Activated,function() if busy then return end; decompileEnabled=not decompileEnabled; dc.Text='Декомпиляция  ·  '..(decompileEnabled and 'ВКЛ' or 'ВЫКЛ') end)
label(body,'Лимит объектов  ·  0 = без ограничения',UDim2.fromOffset(16,191),UDim2.new(1,-32,0,22),C.muted)
local limit=box(body,'0',216)
label(body,'Общий лимит исходников, МБ',UDim2.fromOffset(16,264),UDim2.new(1,-32,0,22),C.muted)
local bytes=box(body,'64',289)
label(body,'Нужны writefile и makefolder. Без appendfile XML ограничен 32 МБ.\nОстановка завершает структуру файлов и отключает дальнейшую декомпиляцию.',UDim2.fromOffset(16,342),UDim2.new(1,-32,0,63),C.muted).TextSize=12
label(body,'Аудио исключено. Серверные данные и Terrain-воксели недоступны.',UDim2.fromOffset(16,406),UDim2.new(1,-32,0,35),C.muted).TextSize=11
local footer=make('Frame',{Position=UDim2.new(0,0,1,-158),Size=UDim2.new(1,0,0,158),BackgroundTransparency=1},panel)
local status=label(footer,'Готов к запуску',UDim2.fromOffset(16,0),UDim2.new(1,-32,0,22),C.accent,Enum.Font.GothamSemibold)
local count=label(footer,'Объекты 0  /  Скрипты 0  /  Исходники 0',UDim2.fromOffset(16,25),UDim2.new(1,-32,0,20),C.muted); count.TextSize=12
local path=label(footer,'PlaceId '..tostring(game.PlaceId),UDim2.fromOffset(16,47),UDim2.new(1,-32,0,22),C.muted); path.TextSize=11; path.TextTruncate=Enum.TextTruncate.AtEnd; path.TextWrapped=false
local start=button(footer,'НАЧАТЬ ДАМП',UDim2.fromOffset(14,80),UDim2.new(.52,-20,0,40),Color3.fromRGB(27,104,98))
local stop=button(footer,'Стоп',UDim2.new(.52,0,0,80),UDim2.new(.22,-6,0,40))
local copy=button(footer,'Путь',UDim2.new(.74,0,0,80),UDim2.new(.26,-14,0,40))
local outputBox=make('TextBox',{Position=UDim2.fromOffset(16,127),Size=UDim2.new(1,-32,0,22),Text='Путь появится после запуска',ClearTextOnFocus=false,TextEditable=false,TextColor3=C.muted,TextSize=11,Font=Enum.Font.Code,BackgroundTransparency=1,TextXAlignment=Enum.TextXAlignment.Left},footer)
local bubble=button(gui,'AERO',UDim2.fromOffset(16,120),UDim2.fromOffset(66,42),C.panel); bubble.Visible=false
local function show() panel.Visible=true; bubble.Visible=false end
env[key]={show=show}
local function cleanup() alive=false; for _,c in ipairs(connections) do c:Disconnect() end; gui:Destroy(); env[key]=nil end
connect(mini.Activated,function() panel.Visible=false; bubble.Visible=true end)
connect(bubble.Activated,show)
connect(close.Activated,function() if busy then stopped=true; closeAfter=true; status.Text='Остановка и завершение файлов…' else cleanup() end end)
connect(stop.Activated,function() if busy then stopped=true; status.Text='Завершаю файлы…' end end)
connect(copy.Activated,function() if output~='' then if fs.clipboard then pcall(fs.clipboard,output); status.Text='Путь скопирован' else status.Text='Копирование недоступно, путь указан ниже' end end end)
local drag,origin,initial
connect(top.InputBegan,function(i) if i.UserInputType==Enum.UserInputType.Touch or i.UserInputType==Enum.UserInputType.MouseButton1 then drag=i; origin=i.Position; initial=panel.Position end end)
connect(UIS.InputChanged,function(i) if drag and (i==drag or i.UserInputType==Enum.UserInputType.MouseMovement) then local d=i.Position-origin; panel.Position=UDim2.new(initial.X.Scale,initial.X.Offset+d.X,initial.Y.Scale,initial.Y.Offset+d.Y) end end)
connect(UIS.InputEnded,function(i) if i==drag or i.UserInputType==Enum.UserInputType.MouseButton1 then drag=nil end end)
local function fit() local cam=workspace.CurrentCamera; if cam then local v=cam.ViewportSize; scale.Scale=math.min(1,math.max(.38,math.min((v.X-24)/510,(v.Y-24)/510))) end end
connect(gui:GetPropertyChangedSignal('AbsoluteSize'),fit); fit()
local engine=buildEngine({game=game,gui=gui,typeof=typeof,new=Instance.new,json=function(v) return Http:JSONEncode(v) end,tags=function(o) return Collection:GetTags(o) end,
    writefile=fs.writefile,appendfile=fs.appendfile,makefolder=fs.makefolder,decompile=fs.decompile,clock=os.clock,wait=function() task.wait() end,spawn=task.spawn})
connect(start.Activated,function()
    if busy then return end
    if not fs.writefile or not fs.makefolder then status.Text='Нет writefile / makefolder в исполнителе'; return end
    local maxObjects=tonumber(limit.Text); local maxMB=tonumber(bytes.Text)
    if not maxObjects or maxObjects<0 or maxObjects%1~=0 or not maxMB or maxMB<1 or maxMB>512 then status.Text='Объекты ≥ 0, исходники от 1 до 512 МБ'; return end
    busy=true; stopped=false; start.Text='ИДЁТ ЭКСПОРТ'; status.Text='Подготовка…'
    output='AeroDump_'..tostring(game.PlaceId)..'_'..os.date('!%Y%m%d_%H%M%S')..'_'..Http:GenerateGUID(false):sub(1,8); outputBox.Text=output
    local cfg={output=output,mode=mode,filter=filter.Text,objectLimit=maxObjects,sources=true,decompile=decompileEnabled,decompileTimeout=8,sourceLimitBytes=4*1024*1024,totalSourceLimitBytes=math.floor(maxMB*1024*1024),fallbackBufferBytes=32*1024*1024,metadataChunk=100}
    task.spawn(function()
        local ok,result=xpcall(function() return engine.run(cfg,function(phase,n,p,r)
            if not alive then return end; status.Text=phase; path.Text=p; count.Text=string.format('Объекты %d  /  Скрипты %d  /  Исходники %d',n,r.scripts,r.sources)
        end,function() return stopped end) end,function(e) return tostring(e) end)
        busy=false
        if alive then
            start.Text='НАЧАТЬ ДАМП'
            if ok then status.Text=result.status=='complete_client_snapshot' and 'Готово · клиентский снимок' or 'Сохранён частичный дамп'; count.Text=string.format('%d объектов · %d/%d исходников · %.1f с',result.objects,result.sources,result.scripts,result.elapsedSeconds)
            else
                if fs.writefile then pcall(fs.writefile,output..'/ERROR.txt',result..'\nExport incomplete. See manifest.json and existing metadata chunks.') end
                status.Text='Ошибка · см. ERROR.txt'; path.Text=result; warn('[Aero Dumper] '..result..' | '..output) end
            if closeAfter then cleanup() end
        end
    end)
end)
