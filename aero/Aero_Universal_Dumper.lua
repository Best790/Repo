-- Aero Universal Dumper 1.2.1 | client snapshot | no external dependencies
-- Does not call remotes, teleport, load external code, or execute dumped scripts.
local VERSION = '1.2.1'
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
        s=tostring(s)
        if utf8 and utf8.len then local ok,n=pcall(utf8.len,s); if not ok or not n then s=E.jsonSafe(s) end end
        return (s:gsub('[%z\1-\8\11\12\14-\31]',''):gsub('&','&amp;'):gsub('<','&lt;'):gsub('>','&gt;'):gsub('"','&quot;'):gsub("'",'&apos;'))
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
    -- JSON accepts finite numbers, valid UTF-8 and acyclic tables only.
    -- Keep a bounded report of every category of replacement instead of aborting a scene.
    function E.jsonSafe(value)
        local diagnostics={replacements=0,samples={}}
        local active={}; local visited=0
        local function note(path,reason)
            diagnostics.replacements=diagnostics.replacements+1
            if #diagnostics.samples<16 then diagnostics.samples[#diagnostics.samples+1]={path=path,reason=reason} end
        end
        local function text(s,path)
            if utf8 and utf8.len then local ok,n=pcall(utf8.len,s); if ok and n then return s end end
            local parts={}; local i=1; local changed=false
            while i<=#s do
                local b=s:byte(i); local count=0
                if b<128 then count=1 elseif b>=194 and b<=223 then count=2 elseif b>=224 and b<=239 then count=3 elseif b>=240 and b<=244 then count=4 end
                local valid=count>0 and i+count-1<=#s
                if valid then
                    for j=1,count-1 do local c=s:byte(i+j); if not c or c<128 or c>191 then valid=false; break end end
                    local c=s:byte(i+1)
                    if count==3 and ((b==224 and c<160) or (b==237 and c>=160)) then valid=false end
                    if count==4 and ((b==240 and c<144) or (b==244 and c>=144)) then valid=false end
                end
                if valid then parts[#parts+1]=s:sub(i,i+count-1); i=i+count else parts[#parts+1]='\239\191\189'; i=i+1; changed=true end
            end
            if changed then note(path,'invalid_utf8') end
            return table.concat(parts)
        end
        local clean
        clean=function(v,path,depth)
            visited=visited+1
            if depth>64 or visited>250000 then note(path,'serialization_limit'); return {type='omitted',reason='serialization_limit'} end
            local t=type(v)
            if t=='nil' or t=='boolean' then return v end
            if t=='number' then
                if v~=v or v==math.huge or v==-math.huge then note(path,'nonfinite_number'); return {type='nonfinite_number',value=v~=v and 'NaN' or (v>0 and 'Infinity' or '-Infinity')} end
                return v
            end
            if t=='string' then return text(v,path) end
            if t~='table' then note(path,'unsupported_'..t); return {type=api.typeof(v),value=text(tostring(v),path)} end
            if active[v] then note(path,'cycle'); return {type='omitted',reason='cycle'} end
            active[v]=true
            local result={}; local count,maxIndex,array=0,0,true
            for k in pairs(v) do count=count+1; if type(k)~='number' or k<1 or k%1~=0 then array=false elseif k>maxIndex then maxIndex=k end end
            array=array and count==maxIndex
            if array then
                for i=1,maxIndex do result[i]=clean(v[i],path..'['..i..']',depth+1) end
            else
                for k,x in pairs(v) do
                    local name=type(k)=='string' and text(k,path..'.<key>') or ('['..type(k)..']'..text(tostring(k),path..'.<key>'))
                    if result[name]~=nil then note(path,'key_collision'); local suffix=2; local base=name; repeat name=base..'#'..suffix; suffix=suffix+1 until result[name]==nil end
                    result[name]=clean(x,path..'.'..name,depth+1)
                end
            end
            active[v]=nil; return result
        end
        return clean(value,'$',0),diagnostics
    end
    function E.jsonFallback(value)
        local function quote(s)
            return '"'..s:gsub('[%z\1-\31\\"]',function(c)
                if c=='"' then return '\\"' elseif c=='\\' then return '\\\\' end
                return string.format('\\u%04x',c:byte())
            end)..'"'
        end
        local encode
        encode=function(v)
            local t=type(v)
            if t=='nil' then return 'null' elseif t=='boolean' then return tostring(v) elseif t=='number' then return string.format('%.17g',v) elseif t=='string' then return quote(v) end
            local n,maxIndex,array=0,0,true
            for k in pairs(v) do n=n+1; if type(k)~='number' or k<1 or k%1~=0 then array=false elseif k>maxIndex then maxIndex=k end end
            array=array and n==maxIndex and n>0
            local parts={}
            if array then for i=1,maxIndex do parts[#parts+1]=encode(v[i]) end; return '['..table.concat(parts,',')..']' end
            local keys={}; for k in pairs(v) do keys[#keys+1]=k end; table.sort(keys)
            for _,k in ipairs(keys) do parts[#parts+1]=quote(k)..':'..encode(v[k]) end
            return '{'..table.concat(parts,',')..'}'
        end
        return encode(value)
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
        report.serialization={replacements=0,nativeFallbacks=0,samples={}}
        local function json(v)
            local cleaned,d=E.jsonSafe(v)
            local diag=report.serialization
            diag.replacements=diag.replacements+d.replacements
            for _,sample in ipairs(d.samples) do if #diag.samples<16 then diag.samples[#diag.samples+1]=sample end end
            if v==report then cleaned.serialization=E.jsonSafe(diag) end
            local ok,encoded=pcall(api.json,cleaned)
            if ok and type(encoded)=='string' then return encoded end
            diag.nativeFallbacks=diag.nativeFallbacks+1
            if v==report then cleaned.serialization=E.jsonSafe(diag) end
            return E.jsonFallback(cleaned)
        end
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
        report.exportTotal=0
        for _,n in ipairs(nodes) do if n.keep then report.exportTotal=report.exportTotal+1 end end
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
if env[key] then
    if env[key].show then env[key].show() end
    if env[key].version~=VERSION then warn('[Aero] Закрой старое окно крестиком и выполни новый скрипт ещё раз.') end
    return
end
local me=Players.LocalPlayer
assert(me,'Запускай после загрузки плейса на клиенте')
local function capability(n) local f=env[n] or _G[n]; if type(f)=='function' then return f end end
local fs={writefile=capability('writefile'),makefolder=capability('makefolder'),appendfile=capability('appendfile'),decompile=capability('decompile'),clipboard=capability('setclipboard') or capability('toclipboard')}
-- Visual reference supplied by user: NullTrace screenshot and src.zip, cheat_view.cpp.
-- Native source was inspected; interface below is an independent Roblox UI implementation.
local C={bg=Color3.fromRGB(8,8,9),card=Color3.fromRGB(14,14,15),input=Color3.fromRGB(10,10,11),line=Color3.fromRGB(31,31,33),text=Color3.fromRGB(235,235,238),muted=Color3.fromRGB(123,123,129),accent=Color3.fromRGB(245,245,247),green=Color3.fromRGB(70,225,178),red=Color3.fromRGB(255,119,143)}
local connections={}; local alive,busy,stopped,closeAfter=true,false,false,false
local output,mode,tab='', 'full','export'
local decompileEnabled=true
local started=0; local lastReport; local runState='idle'; local lastPhase='Готов к запуску'
local function connect(s,f) local c=s:Connect(f); connections[#connections+1]=c; return c end
local function make(class,name,p,props)
    local x=Instance.new(class); x.Name=name
    for k,v in pairs(props or {}) do x[k]=v end; x.Parent=p; return x
end
local function round(x,r) make('UICorner','Corner',x,{CornerRadius=UDim.new(0,r or 5)}) end
local function outline(x,color) return make('UIStroke','Outline',x,{Color=color or C.line,Thickness=1,Transparency=.25}) end
local function label(p,name,text,x,y,w,h,size,color)
    return make('TextLabel',name,p,{Text=text,Position=UDim2.fromOffset(x,y),Size=UDim2.new(w>1 and 0 or w,w>1 and w or 0,0,h),BackgroundTransparency=1,TextColor3=color or C.text,TextSize=size or 14,Font=Enum.Font.Gotham,TextXAlignment=Enum.TextXAlignment.Left,TextWrapped=true})
end
local function button(p,name,text,x,y,w,h,bg)
    local b=make('TextButton',name,p,{Text=text,Position=UDim2.fromOffset(x,y),Size=UDim2.fromOffset(w,h),BackgroundColor3=bg or C.card,BorderSizePixel=0,TextColor3=C.text,Font=Enum.Font.GothamSemibold,TextSize=14,AutoButtonColor=true}); round(b,5); return b
end
local function frame(p,name) local f=make('Frame',name,p,{BackgroundColor3=C.card,BorderSizePixel=0}); round(f,5); return f end
local function field(p,name,text)
    local b=make('TextBox',name,p,{Text=text,ClearTextOnFocus=false,BackgroundColor3=C.input,BorderSizePixel=0,TextColor3=C.text,PlaceholderColor3=C.muted,Font=Enum.Font.Code,TextSize=14,TextXAlignment=Enum.TextXAlignment.Left})
    round(b,4); outline(b); make('UIPadding','Padding',b,{PaddingLeft=UDim.new(0,12),PaddingRight=UDim.new(0,12)}); return b
end
local gui=make('ScreenGui','AeroUniversalDumper',me:WaitForChild('PlayerGui'),{ResetOnSpawn=false,DisplayOrder=199,ZIndexBehavior=Enum.ZIndexBehavior.Sibling,IgnoreGuiInset=false})
local panel=frame(gui,'Window'); panel.BackgroundColor3=C.bg; panel.Active=true; panel.AnchorPoint=Vector2.new(.5,.5); panel.Position=UDim2.fromScale(.5,.5); panel.ClipsDescendants=true; outline(panel)
local header=make('Frame','Header',panel,{BackgroundTransparency=1,Active=true,Size=UDim2.new(1,0,0,66)})
local logo=button(header,'Logo','A',16,13,40,40,Color3.fromRGB(10,10,11)); logo.TextSize=24
local title=label(header,'Title','AERO / DUMPER',68,12,260,23,18); title.Font=Enum.Font.GothamBold
local subtitle=label(header,'Subtitle','UNIVERSAL  ·  v'..VERSION,68,36,260,17,10,C.muted)
local mini=button(header,'Minimize','−',0,13,38,38)
local close=button(header,'Close','×',0,13,38,38); close.TextColor3=C.red
local nav=make('Frame','Navigation',panel,{BackgroundTransparency=1,Position=UDim2.fromOffset(16,69),Size=UDim2.new(1,-32,0,40)})
local tabs={}
local pages={}
for i,v in ipairs({{'export','Экспорт'},{'settings','Настройки'},{'results','Результат'}}) do
    tabs[v[1]]=button(nav,'Tab_'..v[1],v[2],0,0,100,38)
    pages[v[1]]=make('ScrollingFrame','Page_'..v[1],panel,{Position=UDim2.fromOffset(16,121),Size=UDim2.new(1,-32,1,-219),CanvasSize=UDim2.fromOffset(0,500),BackgroundTransparency=1,BorderSizePixel=0,ScrollBarThickness=3,ScrollBarImageColor3=C.accent,ScrollingDirection=Enum.ScrollingDirection.Y,Visible=false})
end
local railButtons={}
local railMark
local navMarks={}
local function selectTab(name)
    tab=name
    for k,b in pairs(railButtons) do b.TextColor3=k==name and C.text or C.muted end
    if railMark then local row=({export=0,settings=1,results=2})[name]; railMark.Position=UDim2.fromOffset(4,20+row*57) end
    for k,m in pairs(navMarks) do m.Visible=k==name end
    for k,p in pairs(pages) do p.Visible=k==name; tabs[k].BackgroundTransparency=1; tabs[k].TextColor3=k==name and C.accent or C.muted end
end
for k,b in pairs(tabs) do connect(b.Activated,function() selectTab(k) end) end
local rail=make('Frame','Sidebar',panel,{Position=UDim2.fromOffset(0,70),Size=UDim2.new(0,55,1,-161),BackgroundTransparency=1})
make('Frame','SidebarDivider',rail,{Position=UDim2.new(1,-1,0,0),Size=UDim2.new(0,1,1,0),BackgroundColor3=C.line,BorderSizePixel=0})
railMark=make('Frame','ActiveMarker',rail,{Position=UDim2.fromOffset(4,20),Size=UDim2.fromOffset(2,22),BackgroundColor3=C.text,BorderSizePixel=0})
for i,v in ipairs({{'export','E'},{'settings','S'},{'results','F'}}) do
    local b=button(rail,'Rail_'..v[1],v[2],10,9+(i-1)*57,38,44); b.BackgroundTransparency=1; b.TextSize=18; railButtons[v[1]]=b
    connect(b.Activated,function() selectTab(v[1]) end)
end
for k,b in pairs(tabs) do navMarks[k]=make('Frame','SelectedLine',b,{Position=UDim2.new(0,10,1,-2),Size=UDim2.new(1,-20,0,1),BackgroundColor3=C.text,BorderSizePixel=0}) end
local overview=pages.export
local hero=frame(overview,'Hero'); hero.Size=UDim2.new(1,-6,0,90)
outline(hero)
label(hero,'HeroTitle','Параметры снимка',16,12,1,24,15).Size=UDim2.new(1,-32,0,24)
label(hero,'HeroTitle2','Клиентский экспорт',16,37,1,23,14,C.accent).Size=UDim2.new(1,-32,0,23)
local place=label(hero,'Place','PLACE '..tostring(game.PlaceId),16,66,1,14,10,C.muted); place.Size=UDim2.new(1,-32,0,14); place.TextWrapped=false; place.TextTruncate=Enum.TextTruncate.AtEnd
local modeLabel=label(overview,'ModeHeading','ОБЛАСТЬ ЭКСПОРТА',0,105,1,18,11,C.muted)
local modeCards={}; local modeBorders={}; local modeDescriptions={}; local modePills={}; local modeKnobs={}
for i,v in ipairs({{'full','Весь клиент','Объекты + исходники','01'},{'map','Карта','Сцена и освещение','02'},{'scripts','Скрипты','Исходники и пути','03'}}) do
    local b=button(overview,'Mode_'..v[1],'',0,132,100,104); b.Text=''
    modeBorders[v[1]]=outline(b)
    local index=label(b,'Index',v[4],12,10,40,16,11,C.accent)
    local name=label(b,'Name',v[2],12,34,100,23,14); name.Font=Enum.Font.GothamSemibold
    local desc=label(b,'Description',v[3],12,63,100,29,11,C.muted)
    local pill=make('Frame','SwitchTrack',b,{Position=UDim2.new(1,-45,0,22),Size=UDim2.fromOffset(30,18),BackgroundColor3=C.line,BorderSizePixel=0}); round(pill,9)
    local knob=make('Frame','SwitchKnob',pill,{Position=UDim2.fromOffset(3,3),Size=UDim2.fromOffset(12,12),BackgroundColor3=C.muted,BorderSizePixel=0}); round(knob,6)
    modePills[v[1]]=pill; modeKnobs[v[1]]=knob
    modeCards[v[1]]=b; modeDescriptions[v[1]]={index=index,title=name,desc=desc}
    connect(b.Activated,function()
        if busy then return end
        mode=v[1]
        for k,o in pairs(modeCards) do local selected=k==mode; o.BackgroundColor3=selected and Color3.fromRGB(21,21,23) or C.card; modeBorders[k].Color=C.line; modePills[k].BackgroundColor3=selected and C.text or C.line; modeKnobs[k].BackgroundColor3=selected and C.bg or C.muted; modeKnobs[k].Position=UDim2.fromOffset(selected and 15 or 3,3) end
    end)
end
modeCards.full.BackgroundColor3=Color3.fromRGB(21,21,23); modeBorders.full.Color=C.line; modePills.full.BackgroundColor3=C.text; modeKnobs.full.BackgroundColor3=C.bg; modeKnobs.full.Position=UDim2.fromOffset(15,3)
local live=frame(overview,'Live'); outline(live); local statLabels={}
for i,v in ipairs({'ОБЪЕКТЫ','СКРИПТЫ','ИСХОДНИКИ'}) do
    local cell=make('Frame','Stat'..i,live,{BackgroundTransparency=1,Position=UDim2.new((i-1)/3,0,0,0),Size=UDim2.new(1/3,0,1,0)})
    local value=label(cell,'Value','0',12,12,1,27,24,i==3 and C.green or C.text); value.Size=UDim2.new(1,-20,0,27); value.Font=Enum.Font.GothamBold
    label(cell,'Caption',v,12,45,1,16,9,C.muted).Size=UDim2.new(1,-16,0,16); statLabels[i]=value
end
local liveTitle=label(live,'LiveTitle','Статистика экспорта',14,12,1,23,14); liveTitle.Size=UDim2.new(1,-28,0,23); liveTitle.Font=Enum.Font.GothamSemibold
make('Frame','LiveDivider',live,{Position=UDim2.fromOffset(14,45),Size=UDim2.new(1,-28,0,1),BackgroundColor3=C.line,BorderSizePixel=0})
local preview=frame(overview,'Preview'); outline(preview)
label(preview,'PreviewHeading','Файлы снимка',14,12,1,23,14).Size=UDim2.new(1,-28,0,23)
make('Frame','PreviewDivider',preview,{Position=UDim2.fromOffset(14,45),Size=UDim2.new(1,-28,0,1),BackgroundColor3=C.line,BorderSizePixel=0})
local previewStatus=label(preview,'PreviewStatus','ОЖИДАНИЕ',14,61,1,19,10,C.muted); previewStatus.Size=UDim2.new(1,-28,0,19)
local fileList=label(preview,'FileList','place.rbxlx\n\nmanifest.json\n\nobjects_00001.json\n\nscripts/*.lua',14,96,1,166,13); fileList.Size=UDim2.new(1,-28,0,166); fileList.Font=Enum.Font.Code; fileList.TextYAlignment=Enum.TextYAlignment.Top
label(preview,'PreviewNote','Состав результата. Исходники и JSON-порции зависят от выбранной области.',14,267,1,58,11,C.muted).Size=UDim2.new(1,-28,0,58)
local details=label(overview,'Details','Результат: RBXLX + Lua + JSON\nСерверные данные и Terrain-воксели недоступны.',0,0,1,42,12,C.muted); details.Size=UDim2.new(1,-10,0,42)
local settings=pages.settings
label(settings,'FilterHeading','Фильтр по пути',0,2,1,23,15)
label(settings,'FilterHint','Пустое поле включает всю выбранную область.',0,28,1,22,12,C.muted).Size=UDim2.new(1,-8,0,22)
local filter=field(settings,'PathFilter',''); filter.Position=UDim2.fromOffset(0,58); filter.Size=UDim2.new(1,-6,0,44); filter.PlaceholderText='Например ReplicatedStorage.Shared'
local toggleCard=frame(settings,'DecompilerCard'); toggleCard.Position=UDim2.fromOffset(0,118); toggleCard.Size=UDim2.new(1,-6,0,78)
label(toggleCard,'Title','Декомпиляция',14,12,1,22,15).Size=UDim2.new(1,-95,0,22)
label(toggleCard,'Hint',fs.decompile and 'Получать недоступный Source' or 'Функция decompile отсутствует',14,38,1,28,11,C.muted).Size=UDim2.new(1,-95,0,28)
local dc=button(toggleCard,'DecompilerToggle','',0,0,62,40); dc.Size=UDim2.fromScale(1,1); dc.BackgroundTransparency=1
local dcTrack=make('Frame','SwitchTrack',dc,{Position=UDim2.new(1,-47,0,29),Size=UDim2.fromOffset(30,18),BackgroundColor3=C.text,BorderSizePixel=0}); round(dcTrack,9)
local dcKnob=make('Frame','SwitchKnob',dcTrack,{Position=UDim2.fromOffset(15,3),Size=UDim2.fromOffset(12,12),BackgroundColor3=C.bg,BorderSizePixel=0}); round(dcKnob,6)
connect(dc.Activated,function() if busy then return end; decompileEnabled=not decompileEnabled; dc:SetAttribute('EnabledState',decompileEnabled); dcTrack.BackgroundColor3=decompileEnabled and C.text or C.line; dcKnob.BackgroundColor3=decompileEnabled and C.bg or C.muted; dcKnob.Position=UDim2.fromOffset(decompileEnabled and 15 or 3,3) end)
label(settings,'LimitHeading','Лимит объектов',0,212,1,22,15)
label(settings,'LimitHint','0 — без ограничения числа объектов',0,238,1,20,12,C.muted).Size=UDim2.new(1,-8,0,20)
local limit=field(settings,'ObjectLimit','0'); limit.Position=UDim2.fromOffset(0,266); limit.Size=UDim2.new(1,-6,0,44)
label(settings,'BudgetHeading','Бюджет исходников, МиБ',0,326,1,22,15)
local bytes=field(settings,'SourceBudget','64'); bytes.Position=UDim2.fromOffset(0,358); bytes.Size=UDim2.new(1,-6,0,44)
local caps=frame(settings,'Capabilities'); caps.Position=UDim2.fromOffset(0,418); caps.Size=UDim2.new(1,-6,0,105)
label(caps,'Title','ВОЗМОЖНОСТИ ИСПОЛНИТЕЛЯ',12,10,1,20,10,C.muted).Size=UDim2.new(1,-24,0,20)
label(caps,'Storage',(fs.writefile and fs.makefolder) and '●  Запись файлов доступна' or '●  Нет writefile / makefolder',12,37,1,22,13,(fs.writefile and fs.makefolder) and C.green or C.red).Size=UDim2.new(1,-24,0,22)
label(caps,'Append',fs.appendfile and '●  Пакетная запись больших XML' or '●  XML-буфер ограничен 32 МиБ',12,66,1,22,12,C.muted).Size=UDim2.new(1,-24,0,22)
settings.CanvasSize=UDim2.fromOffset(0,535)
local results=pages.results
local resultCard=frame(results,'ResultCard'); resultCard.Size=UDim2.new(1,-6,0,114)
local resultHeading=label(resultCard,'ResultHeading','Здесь появится результат',16,14,1,25,19); resultHeading.Size=UDim2.new(1,-32,0,25); resultHeading.Font=Enum.Font.GothamBold
local summary=label(resultCard,'Summary','Запусти экспорт. Счётчики и путь сохранятся\nна этом экране до закрытия окна.',16,49,1,48,13,C.muted); summary.Size=UDim2.new(1,-32,0,48)
label(results,'PathHeading','ПАПКА РЕЗУЛЬТАТА',0,133,1,19,11,C.muted)
local outputBox=field(results,'OutputPath','Путь появится после запуска'); outputBox.Position=UDim2.fromOffset(0,163); outputBox.Size=UDim2.new(1,-6,0,44); outputBox.TextEditable=false
local copy=button(results,'CopyPath','Копировать путь',0,221,200,44)
local logBox=frame(results,'Log'); logBox.Position=UDim2.fromOffset(0,283); logBox.Size=UDim2.new(1,-6,0,158)
label(logBox,'Heading','ПОСЛЕДНЯЯ ОПЕРАЦИЯ',12,10,1,20,10,C.muted).Size=UDim2.new(1,-24,0,20)
local logLabel=label(logBox,'LogText','Ожидание запуска',12,37,1,106,12,C.muted); logLabel.Size=UDim2.new(1,-24,0,106); logLabel.TextYAlignment=Enum.TextYAlignment.Top
results.CanvasSize=UDim2.fromOffset(0,455)
local footer=make('Frame','Footer',panel,{Position=UDim2.new(0,0,1,-91),Size=UDim2.new(1,0,0,91),BackgroundColor3=C.bg,BorderSizePixel=0})
local track=make('Frame','ProgressTrack',footer,{Position=UDim2.fromOffset(16,0),Size=UDim2.new(1,-32,0,3),BackgroundColor3=C.line,BorderSizePixel=0}); round(track,2)
local fill=make('Frame','Progress',track,{Size=UDim2.fromScale(0,1),BackgroundColor3=C.accent,BorderSizePixel=0}); round(fill,2)
local status=label(footer,'Status','Готов к запуску',16,11,1,18,12,C.muted); status.Size=UDim2.new(1,-32,0,18); status.TextWrapped=false; status.TextTruncate=Enum.TextTruncate.AtEnd
local start=button(footer,'Start','Начать экспорт',16,37,230,42,Color3.fromRGB(235,235,238)); start.TextColor3=Color3.fromRGB(9,9,10)
make('UIGradient','Gradient',start,{Color=ColorSequence.new(Color3.fromRGB(246,246,248),Color3.fromRGB(216,216,221)),Rotation=0})
local stop=button(footer,'Stop','Стоп',0,37,86,42); stop.TextColor3=C.muted
local bubble=button(gui,'Restore','AERO',16,120,78,46,Color3.fromRGB(23,23,25)); bubble.Visible=false; outline(bubble,C.accent)
local function show() panel.Visible=true; bubble.Visible=false end
local function cleanup()
    if not alive then return end; alive=false
    for _,c in ipairs(connections) do c:Disconnect() end
    gui:Destroy(); env[key]=nil
end
env[key]={show=show,version=VERSION}
connect(mini.Activated,function() panel.Visible=false; bubble.Visible=true end)
connect(bubble.Activated,show)
connect(close.Activated,function() if busy then stopped=true; closeAfter=true; status.Text='Завершаю файлы перед закрытием…' else cleanup() end end)
connect(stop.Activated,function() if busy then stopped=true; status.Text='Остановка · завершаю структуру файлов…' end end)
connect(copy.Activated,function()
    if output=='' then status.Text='Сначала выполни экспорт'; return end
    if not fs.clipboard then status.Text='Буфер недоступен · путь можно выделить'; return end
    local ok=pcall(fs.clipboard,output); status.Text=ok and 'Путь скопирован' or 'Не удалось скопировать путь'
end)
local dragging,origin,initial
local function viewport()
    local area=gui.AbsoluteSize
    if area and area.X>0 and area.Y>0 then return area end
    local cam=workspace.CurrentCamera; return cam and cam.ViewportSize or Vector2.new(800,600)
end
local function clampPosition(x,y)
    local v=viewport(); local w,h=panel.Size.X.Offset,panel.Size.Y.Offset
    return math.max(w/2+8,math.min(v.X-w/2-8,x)),math.max(h/2+8,math.min(v.Y-h/2-8,y))
end
connect(header.InputBegan,function(i)
    if i.UserInputType==Enum.UserInputType.Touch or i.UserInputType==Enum.UserInputType.MouseButton1 then dragging=i; origin=i.Position; initial=panel.AbsolutePosition+panel.AbsoluteSize/2 end
end)
connect(UIS.InputChanged,function(i)
    if dragging and (i==dragging or i.UserInputType==Enum.UserInputType.MouseMovement) then local d=i.Position-origin; local x,y=clampPosition(initial.X+d.X,initial.Y+d.Y); panel.Position=UDim2.fromOffset(x,y) end
end)
connect(UIS.InputEnded,function(i) if i==dragging or i.UserInputType==Enum.UserInputType.MouseButton1 then dragging=nil end end)
connect(UIS.WindowFocusReleased,function() dragging=nil end)
local function layout()
    local v=viewport()
    local w=math.min(1080,v.X-24); local h=math.min(660,v.Y-40)
    w=math.max(180,w); h=math.max(180,h)
    panel.Size=UDim2.fromOffset(w,h); panel.Position=UDim2.fromScale(.5,.5)
    local wide=w>=780
    mini.Position=UDim2.new(1,-100,0,13); close.Position=UDim2.new(1,-54,0,13)
    title.Size=UDim2.new(0,wide and 190 or w-180,0,23); title.TextSize=w<380 and 14 or 18
    subtitle.Size=title.Size
    nav.Position=wide and UDim2.fromOffset(280,13) or UDim2.fromOffset(64,70)
    nav.Size=wide and UDim2.new(1,-390,0,40) or UDim2.new(1,-80,0,40)
    for i,k in ipairs({'export','settings','results'}) do tabs[k].Position=UDim2.new((i-1)/3,0,0,0); tabs[k].Size=UDim2.new(1/3,-6,0,38); tabs[k].TextSize=w<350 and 11 or 13 end
    local top=wide and 83 or 122
    for _,page in pairs(pages) do page.Position=UDim2.fromOffset(70,top); page.Size=UDim2.new(1,-86,1,-top-100) end
    local contentW=w-92
    local columns=contentW>=760
    local leftW=columns and math.floor(contentW*.36) or contentW
    local middleW=columns and math.floor(contentW*.31) or contentW
    local rightW=columns and contentW-leftW-middleW-24 or contentW
    hero.Position=UDim2.fromOffset(0,0); hero.Size=UDim2.fromOffset(leftW,90)
    modeLabel.Position=UDim2.fromOffset(0,105); modeLabel.Size=UDim2.fromOffset(leftW,18)
    for i,k in ipairs({'full','map','scripts'}) do
        local card=modeCards[k]; local d=modeDescriptions[k]
        card.Position=UDim2.fromOffset(0,132+(i-1)*70); card.Size=UDim2.fromOffset(leftW,62)
        d.index.Visible=false; d.title.Position=UDim2.fromOffset(13,7); d.title.Size=UDim2.new(1,-65,0,22); d.desc.Position=UDim2.fromOffset(13,31); d.desc.Size=UDim2.new(1,-65,0,24); d.title.TextSize=13; d.desc.TextSize=10
    end
    live.Position=UDim2.fromOffset(columns and leftW+12 or 0,columns and 0 or 350); live.Size=UDim2.fromOffset(middleW,266)
    for i,l in ipairs(statLabels) do
        local cell=l.Parent; cell.Position=UDim2.fromOffset(0,52+(i-1)*67); cell.Size=UDim2.new(1,0,0,62)
        l.Position=UDim2.fromOffset(14,20); l.Size=UDim2.new(1,-28,0,30); l.TextSize=25
        local cap=cell:FindFirstChild('Caption'); cap.Position=UDim2.fromOffset(14,0); cap.Size=UDim2.new(1,-28,0,17); cap.TextSize=9
    end
    preview.Position=UDim2.fromOffset(columns and leftW+middleW+24 or 0,columns and 0 or 632); preview.Size=UDim2.fromOffset(rightW,340)
    details.Position=UDim2.fromOffset(0,columns and 354 or 988); details.Size=UDim2.fromOffset(contentW,48)
    overview.CanvasSize=UDim2.fromOffset(0,columns and 414 or 1048)
    footer.Position=UDim2.new(0,55,1,-91); footer.Size=UDim2.new(1,-55,0,91)
    start.Size=UDim2.new(1,-134,0,42); stop.Position=UDim2.new(1,-102,0,37)
end
connect(gui:GetPropertyChangedSignal('AbsoluteSize'),layout)
connect(workspace:GetPropertyChangedSignal('CurrentCamera'),layout)
local cameraConnection
local function watchCamera()
    if cameraConnection then cameraConnection:Disconnect() end
    local cam=workspace.CurrentCamera
    if cam then cameraConnection=connect(cam:GetPropertyChangedSignal('ViewportSize'),layout) end
    layout()
end
connect(workspace:GetPropertyChangedSignal('CurrentCamera'),watchCamera)
watchCamera(); selectTab('export')
local function lock(locked)
    start.Text=locked and 'Экспорт выполняется…' or 'Начать экспорт'; start.AutoButtonColor=not locked; start.BackgroundTransparency=locked and .5 or 0
    stop.TextColor3=locked and C.red or C.muted
    filter.TextEditable=not locked; limit.TextEditable=not locked; bytes.TextEditable=not locked
    for _,b in pairs(modeCards) do b.AutoButtonColor=not locked end
    dc.AutoButtonColor=not locked
end
local function update(phase,n,p,r)
    if not alive then return end
    lastPhase=phase; lastReport=r
    previewStatus.Text=phase=='Готово' and 'СНИМОК ЗАПИСАН' or phase; previewStatus.TextColor3=phase=='Готово' and C.green or C.muted
    statLabels[1].Text=tostring(r.objects>0 and r.objects or n); statLabels[2].Text=tostring(r.scripts); statLabels[3].Text=tostring(r.sources)
    status.Text=phase..'  ·  '..string.format('%.0f с',os.clock()-started)
    logLabel.Text=phase..'\n'..tostring(p)
    if r.exportTotal and r.exportTotal>0 and phase~='Сбор объектов' then fill.Size=UDim2.fromScale(math.min(1,r.objects/r.exportTotal),1)
    else fill.Size=UDim2.fromScale(0,1) end
end
local engine=buildEngine({game=game,gui=gui,typeof=typeof,new=Instance.new,json=function(v) return Http:JSONEncode(v) end,tags=function(o) return Collection:GetTags(o) end,
    writefile=fs.writefile,appendfile=fs.appendfile,makefolder=fs.makefolder,decompile=fs.decompile,clock=os.clock,wait=function() task.wait() end,spawn=task.spawn})
connect(start.Activated,function()
    if busy then return end
    if not fs.writefile or not fs.makefolder then status.Text='Нет writefile / makefolder'; selectTab('settings'); return end
    local maxObjects,maxMB=tonumber(limit.Text),tonumber(bytes.Text)
    if not maxObjects or maxObjects~=maxObjects or maxObjects==math.huge or maxObjects<0 or maxObjects%1~=0 or not maxMB or maxMB~=maxMB or maxMB<1 or maxMB>512 then status.Text='Проверь лимиты · объекты ≥ 0, исходники 1–512 МиБ'; selectTab('settings'); return end
    busy=true; stopped=false; runState='running'; started=os.clock(); fill.Size=UDim2.fromScale(0,1); fill.BackgroundColor3=C.accent; lock(true); selectTab('export')
    for _,l in ipairs(statLabels) do l.Text='0' end
    resultHeading.Text='Экспорт выполняется'; summary.Text='Текущий результат будет здесь после завершения.'
    output='AeroDump_'..tostring(game.PlaceId)..'_'..os.date('!%Y%m%d_%H%M%S')..'_'..Http:GenerateGUID(false):sub(1,8); outputBox.Text=output; status.Text='Подготовка…'; previewStatus.Text='ПОДГОТОВКА'
    local cfg={output=output,mode=mode,filter=filter.Text,objectLimit=maxObjects,sources=true,decompile=decompileEnabled,decompileTimeout=8,sourceLimitBytes=4*1024*1024,totalSourceLimitBytes=math.floor(maxMB*1024*1024),fallbackBufferBytes=32*1024*1024,metadataChunk=100}
    task.spawn(function()
        local ok,r=xpcall(function() return engine.run(cfg,update,function() return stopped end) end,function(e) return tostring(e) end)
        busy=false
        if not alive then return end
        lock(false)
        if ok then
            runState=r.status=='complete_client_snapshot' and 'complete' or 'partial'; fill.Size=UDim2.fromScale(1,1); fill.BackgroundColor3=runState=='complete' and C.green or C.accent
            resultHeading.Text=runState=='complete' and 'Снимок сохранён' or 'Частичный дамп сохранён'
            summary.Text=string.format('%d объектов  ·  %d/%d исходников\n%.1f с  ·  %.2f МиБ исходников',r.objects,r.sources,r.scripts,r.elapsedSeconds,r.sourceBytes/1048576)
            status.Text=resultHeading.Text; update('Готово',r.objects,output,r); status.Text=resultHeading.Text
            logLabel.Text=string.format('Статус: %s\nПропуски: %d · Ошибки: %d\n%s',r.status,r.skipped,r.errors,output)
        else
            previewStatus.Text='ОШИБКА'; previewStatus.TextColor3=C.red
            runState='error'; resultHeading.Text='Экспорт остановлен ошибкой'; summary.Text='Подробности ниже и в ERROR.txt, если файл удалось записать.'; status.Text='Ошибка экспорта'; fill.BackgroundColor3=C.red; logLabel.Text=r
            pcall(fs.writefile,output..'/ERROR.txt','Aero Dumper '..VERSION..'\nStage: '..lastPhase..'\n'..r..'\nExport incomplete. See manifest.json.'); warn('[Aero Dumper] '..r)
        end
        selectTab('results')
        if closeAfter then cleanup() end
    end)
end)
