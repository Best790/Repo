-- Aero Pixel Hub 2.3.0
-- Source evidence from client dumps of place versions 941 and 947.
-- No offsets, signatures or guessed remote names are used.
-- BEGIN ENGINE: isolated from rendering for repeatable tests.
local function createEngine(D)
    local E = {
        cfg = {interval=3, maxCalls=30, gemFloor=0, tokenFloor=0, summonBudget=1000,
            crestBudget=20, scroll='', scrollBudget=20, scrollFloor=0, levelTarget=0, target='', hero='', banner='', stage=1, difficulty=1,
            winLimit=0, slot=1, rarity=1, goal=10000, stopTarget=true, retries=false,
            awakeningNotice=false, rewardNotice=false, wishlist={}},
        jobs={}, history={}, log={}, wins=0, losses=0, calls=0, closed=false,
        generation=0, busy=false, started=D.now(), native={}, changed=false,
    }
    function E:message(s)
        self.log[#self.log+1]=tostring(s)
        if #self.log>50 then table.remove(self.log,1) end
        if self.onMessage then self.onMessage(tostring(s)) end
    end
    function E:data()
        local data=D.data()
        assert(type(data)=='table' and type(data.owned)=='table', 'Данные игрока ещё не загружены')
        return data
    end
    function E:call(remote,...)
        assert(not self.closed,'Хаб закрыт')
        local reply=D.call(remote,...)
        self.calls=self.calls+1
        assert(type(reply)=='table','Нет ответа '..remote..'. Повтор отключён')
        assert(reply.ok==true,tostring(reply.msg or ('Сервер отклонил '..remote)))
        return reply
    end
    function E:event(name,...)
        assert(not self.closed,'Хаб закрыт')
        D.event(name,...)
        self.calls=self.calls+1
    end
    function E:hero()
        local data=self:data(); local key=self.cfg.hero
        assert(type(key)=='string' and D.defs.Chars[key] and data.owned[key]~=nil,'Выбери принадлежащего тебе героя')
        return key,data
    end
    function E:setting(name,value)
        local data=self:data()
        if self.native[name]==nil then self.native[name]={value=data[name]} end
        self:event('Setting',name,value)
        self:message(name..' — команда отправлена, подтверждение смотри в данных игры')
    end
    function E:story(mode) self:setting('storyAuto',mode) end
    function E:startStage()
        local d=self:data()
        local stage,diff=self.cfg.stage,self.cfg.difficulty
        assert(D.story.Diffs[diff] and D.story.Stages[stage],'Нет такого этапа или сложности')
        assert(D.story.DiffUnlocked(d,diff) and D.story.Unlocked(D.story.Prog(d,diff),stage),'Этап закрыт')
        return self:call('Story','start',stage,diff)
    end
    function E:continueStory()
        local diff,stage=D.story.Continue(self:data())
        self.cfg.stage,self.cfg.difficulty=stage,diff
        return self:startStage()
    end
    function E:saveTeam()
        local d=self:data(); assert(self.cfg.slot>=1 and self.cfg.slot<=D.defs.TeamSlots,'Неверный слот')
        local team={}; for i,k in ipairs(d.team or {}) do team[i]=k end
        assert(#team>0,'Команда пуста')
        self:event('TeamSave',self.cfg.slot,team)
    end
    function E:loadTeam()
        local d=self:data(); assert(self.cfg.slot>=1 and self.cfg.slot<=D.defs.TeamSlots,'Неверный слот'); local team=d.teams and d.teams[self.cfg.slot]
        assert(type(team)=='table' and #team>0,'Слот команды пуст')
        self:event('TeamSlot',self.cfg.slot,nil,nil)
    end
    function E:wishlist()
        local key=self:hero(); self.cfg.wishlist[key]=not self.cfg.wishlist[key] or nil
        self:message(key..(self.cfg.wishlist[key] and ' добавлен в избранное' or ' удалён из избранного'))
    end
    function E:awaken()
        local key,d=self:hero(); local ready,reason=D.defs.CanAwaken(d,key)
        assert(ready,reason or 'Условия пробуждения не выполнены')
        return self:call('Evolve',key)
    end
    function E:compare(a,b)
        local d=self:data(); local ga,gb=(d.gear or {})[a],(d.gear or {})[b]
        assert(type(ga)=='table' and type(gb)=='table','Выбери два ID из своего снаряжения')
        return a..' — '..D.equip.Text(ga)..'\n'..b..' — '..D.equip.Text(gb)
    end
    function E:addHistory(text)
        self.history[#self.history+1]=text
        if #self.history>100 then table.remove(self.history,1) end
    end
    function E:begin(name)
        assert(not self.closed,'Хаб закрыт')
        self:data()
        if self.jobs[name] then self.jobs[name]=nil; self:message(name..' остановлен'); return end
        local j={n=0,spent=0,next=0,startGems=tonumber(self:data().gems) or 0,startTokens=tonumber(self:data().crestTokens) or 0}
        if name=='summon' then
            assert(type(D.tierId)=='function','Не найден интерфейс luck tier')
            assert(self.cfg.banner~='', 'Выбери баннер')
            local tier=D.tier()
            assert(type(tier)=='table','Не удалось определить стоимость выбранного luck tier')
            local found
            for _,b in ipairs(D.defs.Banners) do if b.id==self.cfg.banner then found=b end end
            assert(found and D.defs.BannerLive(found,D.serverNow()),'Баннер сейчас недоступен')
            j.banner=found
        elseif name=='crest' or name=='dupe' or name=='xp' then
            j.hero=self:hero()
            if name=='xp' then
                j.scroll=self.cfg.scroll
                assert(D.balance.ScrollById[j.scroll],'Выбери тип XP-свитка')
                j.startScroll=tonumber((self:data().scrolls or {})[j.scroll]) or 0
            end
        end
        self.jobs[name]=j
        self:message(name..' запущен')
    end
    function E:stop()
        self.generation=self.generation+1
        self.jobs={}; self.cfg.retries=false; self.cfg.winLimit=0
        for name in pairs(self.native) do D.event('Setting',name,false) end
        self.native={}
        self:message('Все запущенные хабом действия остановлены')
    end
    function E:close()
        self:stop(); self.closed=true
    end
    function E:result(kind,p)
        if kind~='storyend' or type(p)~='table' or type(p.win)~='boolean' then return end
        if p.win then self.wins=self.wins+1 else self.losses=self.losses+1 end
        if self.cfg.winLimit>0 and self.wins>=self.cfg.winLimit then self:stop(); return end
        if not p.win and self.cfg.retries then self.jobs.retry={n=0,next=D.now()+6} end
    end
    function E:snapshot()
        local d=self:data()
        if not self.base then self.base={gems=tonumber(d.gems) or 0,ore=tonumber(d.ore) or 0} end
        local seconds=math.max(1,D.now()-self.started)
        return {seconds=seconds,gems=tonumber(d.gems) or 0,ore=tonumber(d.ore) or 0,
            gemRate=((tonumber(d.gems) or 0)-self.base.gems)*3600/seconds,
            oreRate=((tonumber(d.ore) or 0)-self.base.ore)*3600/seconds}
    end
    function E:step(name,j)
        if name=='offline' then
            assert(type(D.collectOffline)=='function','Офлайн-адаптер недоступен')
            local token=self.generation
            local result=D.collectOffline(function()
                return self.closed or token~=self.generation or self.jobs[name]~=j
            end)
            if result and result.collected then self:message('Офлайн-награда исчезла из подтверждённой реплики') end
        elseif name=='daily' then
            local ready=D.meta.Claimable(self:data())
            if ready.daily then self:call('Claim','daily') end
        elseif name=='quests' then
            local ready=D.meta.Claimable(self:data())
            if ready.missions or ready.milestones or ready.index then self:call('Claim','all') end
        elseif name=='guild' then
            local view=self:call('Guild','view')
            if not view.checked then self:call('Guild','checkin') end
        elseif name=='guildpass' then
            local view=self:call('Guild','view')
            local pass=view.pass
            if type(pass)=='table' and not pass.paused then
                assert(type(pass.tier)=='number' and type(pass.fr)=='number' and type(pass.pr)=='number','Неизвестный формат Guild.pass')
                local found=false
                for tier=1,math.min(math.floor(pass.tier),D.guild.PassTiers) do
                    local bit=2^(tier-1)
                    if math.floor(pass.fr/bit)%2==0 then
                        self:call('Guild','pass','claim',tier,false); found=true; break
                    elseif pass.paid and pass.paidOn and math.floor(pass.pr/bit)%2==0 then
                        self:call('Guild','pass','claim',tier,true); found=true; break
                    end
                end
                if not found then self:message('Доступных наград гильдейского пропуска нет') end
            end
        elseif name=='retry' then self:call('Story','retry',nil,nil); self.jobs[name]=nil
        elseif name=='dupe' then
            self:call('Level','dupe',j.hero)
        elseif name=='xp' then
            local d=self:data()
            assert((d.owned or {})[j.hero]~=nil,'Герой больше недоступен')
            local level,cap=D.defs.LevelOf(d,j.hero)
            local target=self.cfg.levelTarget>0 and math.min(self.cfg.levelTarget,cap) or cap
            if level>=target then self.jobs[name]=nil; self:message('Достигнут целевой уровень '..level); return end
            local available=math.min(tonumber((d.scrolls or {})[j.scroll]) or 0,j.startScroll-j.spent)
            assert(available-1>=self.cfg.scrollFloor,'Достигнут остаток XP-свитков')
            assert(j.spent+1<=self.cfg.scrollBudget,'Достигнут бюджет XP-свитков')
            -- One scroll per request keeps budget accounting exact, including near the level cap.
            local reply=self:call('Level','scroll',j.hero,j.scroll,1)
            assert(type(reply.used)=='number' and reply.used==1,'Неизвестное количество использованных свитков. Цикл остановлен')
            j.spent=j.spent+reply.used
            if D.waitForData then D.waitForData() end
        elseif name=='crest' then
            local d=self:data()
            assert(not d.crestPending,'Есть невыбранный crest — сначала оставь или замени его в игре')
            local cost=D.crests.RollCost
            assert(type(cost)=='number' and cost>0,'Неизвестна стоимость crest')
            assert(math.min(tonumber(d.crestTokens) or 0,j.startTokens-j.spent)-cost>=self.cfg.tokenFloor,'Достигнут остаток crest tokens')
            assert(j.spent+cost<=self.cfg.crestBudget,'Достигнут бюджет crest tokens')
            assert(D.crests.Rarities[self.cfg.rarity],'Неверная редкость crest')
            local reply=self:call('Crest','auto',{j.hero,self.cfg.rarity})
            j.spent=j.spent+cost
            local res=reply.res
            assert(type(res)=='table','Неизвестный ответ Crest.auto')
            if res.hit or res.out or res.pending then
                self.jobs[name]=nil
                self:message('Crest остановлен: '..tostring(res.crest or 'нет токенов')..'. Выбор результата — в игровом окне')
            end
        elseif name=='summon' then
            local d=self:data()
            if self.cfg.stopTarget and self.cfg.target~='' and (d.owned or {})[self.cfg.target]~=nil then
                self.jobs[name]=nil; self:message('Нужный герой уже есть'); return
            end
            local tier=D.tier()
            local cost=D.defs.SummonCost(nil,1,nil,tier,j.banner)
            assert(type(cost)=='number' and cost>0,'Не удалось проверить цену призыва')
            assert(j.spent+cost<=self.cfg.summonBudget,'Достигнут бюджет призыва')
            assert(math.min(tonumber(d.gems) or 0,j.startGems-j.spent)-cost>=self.cfg.gemFloor,'Достигнут остаток gems')
            local tierId=D.tierId()
            assert(type(tierId)=='string' and tier.id==tierId,'Luck tier изменился во время расчёта цены')
            assert(D.defs.BannerLive(j.banner,D.serverNow()),'Баннер завершился')
            local gap=D.defs.SummonWait(1)
            assert(type(gap)=='number' and gap>=0,'Неизвестный интервал призыва')
            local reply=self:call('Roll',1,j.banner.id,nil,nil,tierId)
            j.spent=j.spent+cost
            assert(type(reply.results)=='table' and #reply.results>0,'Нет списка результатов в ответе Roll')
            local hit=false
            for _,item in ipairs(reply.results) do
                assert(type(item)=='table' and type(item.key)=='string' and D.defs.Chars[item.key],'Неизвестный формат результата Roll')
                self:addHistory('Выпадение / '..item.key)
                if self.cfg.target~='' and item.key==self.cfg.target then hit=true end
            end
            j.next=D.now()+math.max(self.cfg.interval,gap)
            if hit and self.cfg.stopTarget then self.jobs[name]=nil; self:message('Выпал нужный герой / '..self.cfg.target) end
            if D.waitForData then D.waitForData() end
        else error('Неизвестное действие '..name) end
        j.n=j.n+1
        if j.n>=self.cfg.maxCalls then self.jobs[name]=nil; self:message(name..' — лимит итераций') end
    end
    function E:tick()
        if self.closed or self.busy then return end
        for name,j in pairs(self.jobs) do
            if D.now()>=j.next then
                self.busy=true
                j.next=D.now()+((name=='daily' or name=='quests' or name=='guild' or name=='guildpass' or name=='offline') and 60 or self.cfg.interval)
                local token=self.generation
                D.spawn(function()
                    local ok,err=pcall(function() self:step(name,j) end)
                    self.busy=false
                    if not ok and not self.closed and token==self.generation then
                        self.jobs[name]=nil; self:message(name..' — '..tostring(err))
                    end
                end)
                break
            end
        end
    end
    return E
end
-- END ENGINE

-- BEGIN OFFLINE COLLECTOR: resolves the live game's offline window.
local function createOfflineCollector(D)
    local captions={['claim']=true,['collect']=true,['claim reward']=true,['claim rewards']=true,
        ['collect reward']=true,['collect rewards']=true,['claim offline rewards']=true,
        ['ЗАБРАТЬ']=true,['ПОЛУЧИТЬ']=true,['ЗАБРАТЬ НАГРАДУ']=true,['ПОЛУЧИТЬ НАГРАДУ']=true}
    local function normalize(value)
        return (tostring(value or ''):gsub('<[^>]*>',''):gsub('%s+',' '):match('^%s*(.-)%s*$'):gsub('[!%.]+$','')):lower()
    end
    local function visible(object)
        if not object.Parent then return false end
        local current=object
        while current and current~=D.playerGui do
            if current:IsA('GuiObject') and not current.Visible then return false end
            if current:IsA('ScreenGui') and not current.Enabled then return false end
            current=current.Parent
        end
        return current==D.playerGui
    end
    local function isText(o) return o:IsA('TextLabel') or o:IsA('TextButton') or o:IsA('TextBox') end
    local function inspectButton(button)
        if not button:IsA('GuiButton') or not visible(button) or not button.Active then return false end
        if button.AbsoluteSize.X<=0 or button.AbsoluteSize.Y<=0 then return false end
        local name=button.Name:lower()
        for _,word in ipairs({'buy','purchase','robux','premium','double','paid'}) do
            if name:find(word,1,true) then return false end
        end
        local children=button:GetDescendants()
        if #children>200 then return false end
        children[#children+1]=button
        local caption=false
        for _,object in ipairs(children) do
            if isText(object) and visible(object) then
                local t=normalize(object.Text)
                if t:find('r$',1,true) or t:find('robux',1,true) or t:find('purchase',1,true)
                    or t:find('2x',1,true) or t:find('x2',1,true) then return false end
                if captions[t] then caption=true end
            end
        end
        return caption
    end
    local function marker(text)
        local t=normalize(text)
        return t:find('offline',1,true) or t:find('while you were away',1,true)
            or t=='idle rewards' or t:find('ОФЛАЙН',1,true) or t:find('офлайн',1,true)
    end
    return function(cancelled)
        assert(type(D.fire)=='function','Офлайн-сбор требует доступного firesignal в Delta')
        assert(type(D.pending)=='function','Не найден источник подтверждённых офлайн-данных')
        if not D.pending() then return {collected=false,reason='nothing_pending'} end
        local baseline={}
        for i,object in ipairs(D.playerGui:GetDescendants()) do
            if object:IsA('GuiObject') then baseline[object]=visible(object) end
            if i%500==0 then D.wait(); if cancelled() then return {cancelled=true} end end
        end
        if cancelled() then return {cancelled=true} end
        D.open()
        local deadline=D.now()+8
        local picked
        repeat
            if cancelled() then return {cancelled=true} end
            if not D.pending() then return {collected=false,reason='cleared_before_click'} end
            local objects=D.playerGui:GetDescendants()
            assert(#objects<=20000,'Слишком большой GUI. Сбор остановлен для диагностики')
            local roots={}
            local anyRoot=false
            for _,object in ipairs(objects) do
                if object:IsA('GuiObject') and not object:IsDescendantOf(D.ownGui)
                    and baseline[object]~=true and isText(object) and visible(object) and marker(object.Text) then
                    local node=object.Parent
                    while node and node~=D.playerGui and not node:IsA('ScreenGui') do
                        if node:IsA('GuiObject') and baseline[node]~=true then roots[node]=true; anyRoot=true end
                        node=node.Parent
                    end
                end
            end
            local matches={}
            if anyRoot then
                for _,object in ipairs(objects) do
                    if object:IsA('GuiButton') and not object:IsDescendantOf(D.ownGui)
                        and baseline[object]~=true and inspectButton(object) then
                        local node=object.Parent
                        while node and node~=D.playerGui do
                            if roots[node] then matches[#matches+1]=object; break end
                            node=node.Parent
                        end
                    end
                end
            end
            assert(#matches<=1,'В офлайн-окне несколько кнопок получения. Ничего не нажато')
            picked=matches[1]
            if picked then break end
            D.wait(0.15)
        until D.now()>=deadline
        assert(picked,'В новом офлайн-окне не найдена однозначная CLAIM/COLLECT. Нужен досбор Menus/Loot')
        if cancelled() then return {cancelled=true} end
        if not D.pending() then return {collected=false,reason='cleared_before_click'} end
        assert(visible(picked) and inspectButton(picked),'Кнопка офлайн-награды изменилась перед нажатием')
        local ok,err=pcall(D.fire,picked.Activated,nil,1)
        assert(ok,'Не удалось вызвать игровую кнопку: '..tostring(err))
        deadline=D.now()+12
        repeat
            if cancelled() then return {cancelled=true} end
            if not D.pending() then return {collected=true} end
            D.wait(0.15)
        until D.now()>=deadline
        error('После нажатия offline остался в реплике. Получение не подтверждено, цикл остановлен')
    end
end
-- END OFFLINE COLLECTOR

-- BEGIN UI
local Players=game:GetService('Players')
local Run=game:GetService('RunService')
local Input=game:GetService('UserInputService')
local RS=game:GetService('ReplicatedStorage')
local Http=game:GetService('HttpService')
local me=Players.LocalPlayer
assert(me and Run:IsClient(),'Запусти внутри клиента Roblox')
assert(game.GameId==10774764208,'Aero Pixel — открой Anime Pixel Legends')
local pg=me:WaitForChild('PlayerGui',15); assert(pg,'Нет PlayerGui')
for _,name in ipairs({'AeroPixelHub_v1','AeroPlayerESP_v1','AeroPixelHub_v2'}) do
    local old=pg:FindFirstChild(name)
    if old then
        local stop=old:FindFirstChild('Stop')
        assert(stop and stop:IsA('BindableEvent'),'Не удалось остановить старую копию / '..name)
        stop:Fire()
    end
end
local gui=Instance.new('ScreenGui')
gui.Name='AeroPixelHub_v2'; gui.ResetOnSpawn=false; gui.DisplayOrder=120; gui.ZIndexBehavior=Enum.ZIndexBehavior.Global; gui.Parent=pg
local alive=true
local engine,modules
local connections,cleanup={},{}
local function on(signal,callback)
    local c=signal:Connect(callback); connections[#connections+1]=c; return c
end
local function make(class,parent,props)
    local o=Instance.new(class); for k,v in pairs(props or {}) do o[k]=v end; o.Parent=parent; return o
end
local function round(o,r) make('UICorner',o,{CornerRadius=UDim.new(0,r or 12)}) end
local C={bg=Color3.fromRGB(9,13,24),card=Color3.fromRGB(20,28,44),accent=Color3.fromRGB(73,210,226),
    text=Color3.fromRGB(236,244,252),muted=Color3.fromRGB(139,158,180),red=Color3.fromRGB(251,110,133),
    green=Color3.fromRGB(113,223,162),line=Color3.fromRGB(36,48,67),nav=Color3.fromRGB(14,20,34)}
local function label(parent,value,pos,size,textSize,color)
    return make('TextLabel',parent,{Text=value,Position=pos,Size=size,TextSize=textSize or 14,
        TextColor3=color or C.text,Font=Enum.Font.Gotham,BackgroundTransparency=1,TextXAlignment=Enum.TextXAlignment.Left,
        TextTruncate=Enum.TextTruncate.AtEnd})
end
local function button(parent,value,pos,size)
    local b=make('TextButton',parent,{Text=value,Position=pos,Size=size,Font=Enum.Font.GothamMedium,TextSize=13,
        TextColor3=C.text,BackgroundColor3=C.line,BorderSizePixel=0,AutoButtonColor=true,TextTruncate=Enum.TextTruncate.AtEnd})
    round(b,10); return b
end
local host=make('Frame',gui,{Name='Interface',BackgroundTransparency=1,Size=UDim2.fromScale(1,1)})
local panel=make('Frame',host,{Name='Panel',Size=UDim2.fromOffset(740,540),BackgroundColor3=C.bg,BorderSizePixel=0,ClipsDescendants=true})
round(panel,18)
make('UIStroke',panel,{Color=C.line,Thickness=1})
local scale=make('UIScale',panel,{Scale=1})
local header=make('Frame',panel,{Name='DragHandle',Size=UDim2.new(1,-114,0,68),BackgroundTransparency=1,Active=true})
local logo=make('Frame',header,{Position=UDim2.fromOffset(18,17),Size=UDim2.fromOffset(34,34),BackgroundColor3=C.accent,BorderSizePixel=0})
round(logo,10)
local logoText=label(logo,'A',UDim2.fromOffset(0,0),UDim2.fromScale(1,1),23,C.bg)
logoText.Font=Enum.Font.GothamBold; logoText.TextXAlignment=Enum.TextXAlignment.Center
local title=label(header,'AERO',UDim2.fromOffset(64,14),UDim2.new(1,-72,0,27),23)
title.Font=Enum.Font.GothamBold
label(header,'PIXEL LEGENDS',UDim2.fromOffset(65,42),UDim2.new(1,-74,0,16),10,C.muted)
local mini=button(panel,'−',UDim2.new(1,-102,0,18),UDim2.fromOffset(38,38))
local close=button(panel,'×',UDim2.new(1,-56,0,18),UDim2.fromOffset(38,38)); close.TextColor3=C.red
local bubble=button(host,'AERO',UDim2.fromOffset(12,90),UDim2.fromOffset(78,46)); bubble.Visible=false
make('UIStroke',bubble,{Color=C.accent,Thickness=1})
local footer=make('Frame',panel,{Position=UDim2.new(0,0,1,-66),Size=UDim2.new(1,0,0,66),BackgroundColor3=C.nav,BorderSizePixel=0})
local status=label(footer,'Подключение…',UDim2.fromOffset(18,12),UDim2.new(1,-174,0,19),12,C.text)
local activity=label(footer,'Все действия выключены',UDim2.fromOffset(18,35),UDim2.new(1,-174,0,16),10,C.muted)
local globalStop=button(footer,'Остановить всё',UDim2.new(1,-150,0,12),UDim2.fromOffset(132,42))
globalStop.BackgroundColor3=Color3.fromRGB(57,29,42); globalStop.TextColor3=C.red
footer.ZIndex=40; status.ZIndex=41; activity.ZIndex=41; globalStop.ZIndex=50
local userScale,opacity,fit=100,0,nil
local refreshVisuals=function() end
local messages={}
local function notify(s)
    if alive then
        local text=tostring(s)
        status.Text=text; status:SetAttribute('LastMessage',text)
        if messages[#messages]~=text then messages[#messages+1]=text end
        if #messages>50 then table.remove(messages,1) end
    end
end
local function execute(fn)
    task.spawn(function()
        local ok,result=pcall(fn)
        if not ok then notify(result) elseif result~=nil then notify(result) end
        refreshVisuals()
    end)
end
local function ready() assert(engine,'Дождись загрузки данных игры'); return engine end
local function shutdown()
    if not alive then return end
    if engine then pcall(function() engine:close() end) end
    alive=false
    for _,c in ipairs(connections) do c:Disconnect() end
    for _,f in ipairs(cleanup) do pcall(f) end
    gui:Destroy()
end
on(make('BindableEvent',gui,{Name='Stop'}).Event,shutdown)
on(gui.Destroying,shutdown)
on(close.Activated,shutdown)
on(mini.Activated,function() panel.Visible=false; bubble.Visible=true end)
on(bubble.Activated,function() panel.Visible=true; bubble.Visible=false end)
on(globalStop.Activated,function() execute(function() ready():stop() end) end)
local pages,tabs,counts,entries,rowLayouts={},{},{},{},{}
local names={'Бой','Герои','Награды','Статистика','Настройки'}
local descriptions={'Сюжет и автоматические бои','Призывы, команда и улучшения','Ежедневные и офлайн-награды','Результаты текущей сессии','Внешний вид и параметры хаба'}
local sidebar=make('Frame',panel,{Name='Navigation',BackgroundColor3=C.nav,BorderSizePixel=0})
round(sidebar,13)
local navCaption=label(sidebar,'РАЗДЕЛЫ',UDim2.fromOffset(14,12),UDim2.new(1,-28,0,18),10,C.muted)
local navScroll=make('ScrollingFrame',sidebar,{Name='NavigationScroll',BackgroundTransparency=1,BorderSizePixel=0,CanvasSize=UDim2.fromOffset(0,260),ScrollBarThickness=0,ScrollingDirection=Enum.ScrollingDirection.Y})
local navPadding={}
local logButton=button(sidebar,'Журнал',UDim2.new(0,8,1,-49),UDim2.new(1,-16,0,38))
local content=make('Frame',panel,{Name='Content',BackgroundTransparency=1})
local pageTitle=label(content,names[1],UDim2.fromOffset(0,0),UDim2.new(0.45,-8,0,32),21)
pageTitle.Font=Enum.Font.GothamBold
local search=make('TextBox',content,{Name='FeatureSearch',Position=UDim2.new(0.46,0,0,0),Size=UDim2.new(0.54,0,0,36),
    Text='',PlaceholderText='Поиск функций',PlaceholderColor3=C.muted,TextColor3=C.text,TextSize=13,Font=Enum.Font.Gotham,
    BackgroundColor3=C.card,BorderSizePixel=0,ClearTextOnFocus=false,TextXAlignment=Enum.TextXAlignment.Left})
round(search,10)
make('UIPadding',search,{PaddingLeft=UDim.new(0,12),PaddingRight=UDim.new(0,40)})
local searchClear=button(content,'×',UDim2.new(1,-32,0,4),UDim2.fromOffset(28,28))
searchClear.Name='ClearSearch'; searchClear.Visible=false; searchClear.BackgroundTransparency=1; searchClear.TextColor3=C.muted
local pageHint=label(content,descriptions[1],UDim2.fromOffset(0,39),UDim2.new(1,0,0,20),11,C.muted)
local emptyLabel=label(content,'Ничего не найдено',UDim2.fromOffset(0,92),UDim2.new(1,0,0,32),14,C.muted)
emptyLabel.Visible=false; emptyLabel.TextXAlignment=Enum.TextXAlignment.Center
local selectedPage,query,compact=1,'',false
local function plainTitle(value) return (tostring(value):gsub('^%d+%s*·%s*','')) end
local lowerRussian={['А']='а',['Б']='б',['В']='в',['Г']='г',['Д']='д',['Е']='е',['Ё']='ё',['Ж']='ж',['З']='з',['И']='и',['Й']='й',['К']='к',['Л']='л',['М']='м',['Н']='н',['О']='о',['П']='п',['Р']='р',['С']='с',['Т']='т',['У']='у',['Ф']='ф',['Х']='х',['Ц']='ц',['Ч']='ч',['Ш']='ш',['Щ']='щ',['Ъ']='ъ',['Ы']='ы',['Ь']='ь',['Э']='э',['Ю']='ю',['Я']='я'}
local function normalize(value)
    local text=tostring(value):lower()
    for upper,lower in pairs(lowerRussian) do text=text:gsub(upper,lower) end
    return text
end
local function selectPage(index)
    selectedPage=index; pageTitle.Text=names[index]
    for j,p in ipairs(pages) do
        p.Visible=j==index
        tabs[j].BackgroundColor3=j==index and Color3.fromRGB(25,63,75) or C.nav
        tabs[j].TextColor3=j==index and C.accent or C.muted
    end
end
local function filterRows()
    searchClear.Visible=query~=''
    local results={0,0,0,0,0}
    for _,entry in ipairs(entries) do
        local matches=query=='' or normalize(entry.search):find(query,1,true)~=nil
        entry.row.Visible=matches
        if matches then results[entry.page]=results[entry.page]+1 end
    end
    if query~='' and results[selectedPage]==0 then
        for i,n in ipairs(results) do if n>0 then selectPage(i); break end end
    end
    for i,n in ipairs(results) do counts[i].Text=tostring(n); counts[i].Visible=not compact end
    pageHint.Text=query=='' and descriptions[selectedPage] or ('Совпадений в разделе / '..results[selectedPage])
    emptyLabel.Visible=results[selectedPage]==0
end
for i,name in ipairs(names) do
    local index=i
    tabs[i]=button(navScroll,name,UDim2.fromOffset(8,(i-1)*52),UDim2.new(1,-16,0,44))
    tabs[i].TextXAlignment=Enum.TextXAlignment.Left
    navPadding[i]=make('UIPadding',tabs[i],{PaddingLeft=UDim.new(0,12),PaddingRight=UDim.new(0,26)})
    counts[i]=label(tabs[i],'0',UDim2.new(1,-28,0,0),UDim2.fromOffset(20,44),10,C.muted)
    counts[i].TextXAlignment=Enum.TextXAlignment.Center
    pages[i]=make('ScrollingFrame',content,{Name='Page'..i,Position=UDim2.fromOffset(0,70),Size=UDim2.new(1,0,1,-70),
        BackgroundTransparency=1,BorderSizePixel=0,CanvasSize=UDim2.fromOffset(0,0),AutomaticCanvasSize=Enum.AutomaticSize.Y,
        ScrollingDirection=Enum.ScrollingDirection.Y,ScrollBarThickness=3,ScrollBarImageColor3=C.accent,Visible=i==1})
    make('UIListLayout',pages[i],{Padding=UDim.new(0,8),SortOrder=Enum.SortOrder.LayoutOrder})
    make('UIPadding',pages[i],{PaddingRight=UDim.new(0,7),PaddingBottom=UDim.new(0,6)})
    on(tabs[i].Activated,function() selectPage(index); filterRows() end)
end
selectPage(1)
on(searchClear.Activated,function() search.Text='' end)
on(search:GetPropertyChangedSignal('Text'),function()
    query=normalize(search.Text):gsub('^%s+',''):gsub('%s+$','')
    filterRows()
end)
local logOverlay=make('Frame',panel,{Name='LogOverlay',Size=UDim2.new(1,0,1,-66),BackgroundColor3=C.bg,BackgroundTransparency=0.08,ZIndex=20,Visible=false,Active=true})
local logCard=make('Frame',logOverlay,{Position=UDim2.fromOffset(16,16),Size=UDim2.new(1,-32,1,-32),BackgroundColor3=C.nav,BorderSizePixel=0,ZIndex=21})
round(logCard,14)
local logTitle=label(logCard,'Журнал событий',UDim2.fromOffset(16,12),UDim2.new(1,-80,0,28),18); logTitle.ZIndex=22
local logClose=button(logCard,'×',UDim2.new(1,-52,0,10),UDim2.fromOffset(38,38)); logClose.ZIndex=22
local logScroll=make('ScrollingFrame',logCard,{Position=UDim2.fromOffset(16,62),Size=UDim2.new(1,-32,1,-78),BackgroundTransparency=1,
    BorderSizePixel=0,CanvasSize=UDim2.fromOffset(0,0),AutomaticCanvasSize=Enum.AutomaticSize.Y,ScrollBarThickness=3,ZIndex=22})
local logText=label(logScroll,'Событий пока нет',UDim2.fromOffset(0,0),UDim2.new(1,-10,0,0),12,C.muted)
logText.AutomaticSize=Enum.AutomaticSize.Y; logText.TextWrapped=true; logText.TextTruncate=Enum.TextTruncate.None
logText.TextYAlignment=Enum.TextYAlignment.Top; logText.ZIndex=23
on(logButton.Activated,function()
    local items=messages
    logText.Text=#items>0 and table.concat(items,'\n\n') or status.Text
    logOverlay.Visible=true
end)
on(logClose.Activated,function() logOverlay.Visible=false end)
local picker=make('Frame',panel,{Name='SelectionOverlay',Size=UDim2.new(1,0,1,-66),BackgroundColor3=C.bg,BackgroundTransparency=0.05,ZIndex=30,Visible=false,Active=true})
local pickerCard=make('Frame',picker,{Position=UDim2.fromOffset(16,16),Size=UDim2.new(1,-32,1,-32),BackgroundColor3=C.nav,BorderSizePixel=0,ZIndex=31})
round(pickerCard,14)
local pickerTitle=label(pickerCard,'Выбор',UDim2.fromOffset(16,12),UDim2.new(1,-80,0,28),18); pickerTitle.ZIndex=32
local pickerClose=button(pickerCard,'×',UDim2.new(1,-52,0,10),UDim2.fromOffset(38,38)); pickerClose.ZIndex=32
local pickerSearch=make('TextBox',pickerCard,{Name='SelectionSearch',Position=UDim2.fromOffset(16,56),Size=UDim2.new(1,-32,0,40),
    BackgroundColor3=C.card,BorderSizePixel=0,Text='',PlaceholderText='Поиск по имени или ID',PlaceholderColor3=C.muted,
    Font=Enum.Font.Gotham,TextSize=14,TextColor3=C.text,ClearTextOnFocus=false,TextXAlignment=Enum.TextXAlignment.Left,ZIndex=32})
round(pickerSearch,9)
make('UIPadding',pickerSearch,{PaddingLeft=UDim.new(0,12),PaddingRight=UDim.new(0,10)})
local pickerList=make('ScrollingFrame',pickerCard,{Name='SelectionList',Position=UDim2.fromOffset(16,110),Size=UDim2.new(1,-32,1,-126),
    BackgroundTransparency=1,BorderSizePixel=0,CanvasSize=UDim2.fromOffset(0,0),AutomaticCanvasSize=Enum.AutomaticSize.Y,ScrollBarThickness=3,ZIndex=32})
make('UIListLayout',pickerList,{Padding=UDim.new(0,7),SortOrder=Enum.SortOrder.LayoutOrder})
make('UIPadding',pickerList,{PaddingRight=UDim.new(0,6)})
local choiceItems,choiceConnections={},{}
local pickerEmpty=label(pickerCard,'Нет совпадений',UDim2.fromOffset(16,120),UDim2.new(1,-32,0,26),14,C.muted)
pickerEmpty.TextXAlignment=Enum.TextXAlignment.Center; pickerEmpty.ZIndex=33; pickerEmpty.Visible=false
local function clearChoices()
    for _,connection in ipairs(choiceConnections) do connection:Disconnect() end
    for _,item in ipairs(choiceItems) do item.button:Destroy() end
    choiceItems,choiceConnections={},{}
end
cleanup[#cleanup+1]=clearChoices
local function filterChoices()
    local q=normalize(pickerSearch.Text):gsub('^%s+',''):gsub('%s+$','')
    local found=0
    for _,item in ipairs(choiceItems) do
        item.button.Visible=q=='' or normalize(item.name):find(q,1,true)~=nil
        if item.button.Visible then found=found+1 end
    end
    pickerEmpty.Visible=found==0
end
on(pickerSearch:GetPropertyChangedSignal('Text'),filterChoices)
on(pickerClose.Activated,function() picker.Visible=false end)
local function choose(title,options,current,apply)
    clearChoices()
    pickerTitle.Text=title; pickerSearch.Text=''; logOverlay.Visible=false
    pickerList.CanvasPosition=Vector2.new(0,0)
    for index,option in ipairs(options) do
        local value,display=option.value,option.label
        local b=button(pickerList,display,UDim2.fromOffset(0,0),UDim2.new(1,0,0,46))
        b.Name='Choice'..index; b.LayoutOrder=index; b.ZIndex=33
        b:SetAttribute('Value',value)
        b.TextXAlignment=Enum.TextXAlignment.Left
        make('UIPadding',b,{PaddingLeft=UDim.new(0,14),PaddingRight=UDim.new(0,12)})
        if value==current then b.BackgroundColor3=C.accent; b.TextColor3=C.bg end
        choiceItems[#choiceItems+1]={button=b,name=display..' '..tostring(value)}
        choiceConnections[#choiceConnections+1]=b.Activated:Connect(function()
            local ok,err=pcall(apply,value)
            if ok then picker.Visible=false; notify('Выбрано / '..display) else notify(err) end
            refreshVisuals()
        end)
    end
    filterChoices(); picker.Visible=true
end

local order=0
local function row(page,height,searchText)
    order=order+1
    local r=make('Frame',pages[page],{Name='Card'..order,Size=UDim2.new(1,0,0,height or 78),BackgroundColor3=C.card,BorderSizePixel=0,LayoutOrder=order})
    round(r,12)
    make('UIStroke',r,{Name='CardBorder',Color=C.line,Thickness=1,Transparency=0.4})
    entries[#entries+1]={row=r,page=page,search=searchText or ''}
    return r
end
local function information(page,value,height)
    local r=row(page,height or 76,value)
    local l=label(r,value,UDim2.fromOffset(14,12),UDim2.new(1,-28,1,-24),12,C.muted)
    l.TextWrapped=true; l.TextYAlignment=Enum.TextYAlignment.Top; l.TextTruncate=Enum.TextTruncate.AtEnd; r.ClipsDescendants=true
    return l
end
local paints={}
local configFields={}
local jobNames={['Автопризыв x1']='summon',['Прокачка XP-свитками']='xp',['Улучшать дубликатами']='dupe',
    ['Автопереброс crest']='crest',['Ежедневная награда']='daily',['Задания и достижения']='quests',
    ['Автосбор офлайн']='offline',['Гильдейская отметка']='guild',['Гильдейский пропуск']='guildpass'}
local function action(page,title,desc,caption,fn)
    title=plainTitle(title)
    local r=row(page,78,title..' '..desc..' '..caption)
    local heading=label(r,title,UDim2.fromOffset(14,12),UDim2.new(1,-168,0,23),14)
    heading.Font=Enum.Font.GothamMedium
    local description=label(r,desc,UDim2.fromOffset(14,38),UDim2.new(1,-168,0,29),11,C.muted); description.TextWrapped=true
    local b=button(r,caption,UDim2.new(1,-144,0,17),UDim2.fromOffset(130,44))
    local job=caption=='Старт/стоп' and jobNames[title] or nil
    local inflight=false
    local function paint()
        if job then
            local active=engine and engine.jobs[job]~=nil
            b.Text=active and 'Остановить' or 'Запустить'
            b.TextColor3=active and C.bg or C.accent
            b.BackgroundColor3=active and C.accent or Color3.fromRGB(26,56,69)
            r:FindFirstChild('CardBorder').Color=active and C.accent or C.line
        end
    end
    paints[#paints+1]=paint; paint()
    on(b.Activated,function()
        if inflight then return end
        inflight=true
        task.spawn(function()
            local ok,result=pcall(fn)
            inflight=false
            if not ok then notify(result) elseif result~=nil then notify(result) end
            refreshVisuals()
        end)
    end)
    rowLayouts[#rowLayouts+1]=function(small)
        r.Size=UDim2.new(1,0,0,small and 120 or 78)
        heading.Size=UDim2.new(1,small and -28 or -168,0,23)
        description.Size=UDim2.new(1,small and -28 or -168,0,29)
        b.Position=small and UDim2.new(1,-144,0,68) or UDim2.new(1,-144,0,17)
    end
    return b
end
local function toggle(page,title,desc,get,set)
    title=plainTitle(title)
    local r=row(page,78,title..' '..desc)
    local heading=label(r,title,UDim2.fromOffset(14,12),UDim2.new(1,-113,0,23),14)
    local description=label(r,desc,UDim2.fromOffset(14,38),UDim2.new(1,-113,0,29),11,C.muted); description.TextWrapped=true
    local b=button(r,'',UDim2.new(1,-76,0,23),UDim2.fromOffset(60,32)); round(b,16)
    local knob=make('Frame',b,{Size=UDim2.fromOffset(24,24),Position=UDim2.fromOffset(4,4),BackgroundColor3=C.text,BorderSizePixel=0}); round(knob,12)
    local function paint()
        local ok,value=pcall(get); value=ok and value
        b.BackgroundColor3=value and C.accent or Color3.fromRGB(58,68,85)
        knob.Position=UDim2.fromOffset(value and 32 or 4,4)
        knob.BackgroundColor3=value and C.bg or C.text
    end
    paints[#paints+1]=paint; paint()
    on(b.Activated,function() execute(function() set(not get()) end) end)
    rowLayouts[#rowLayouts+1]=function(small)
        r.Size=UDim2.new(1,0,0,small and 112 or 78)
        heading.Size=UDim2.new(1,small and -28 or -113,0,23)
        description.Size=UDim2.new(1,small and -28 or -113,0,29)
        b.Position=small and UDim2.new(1,-76,0,72) or UDim2.new(1,-76,0,23)
    end
    return b
end
local function field(page,title,default,apply)
    title=plainTitle(title)
    local r=row(page,96,title)
    label(r,title,UDim2.fromOffset(14,9),UDim2.new(1,-28,0,26),13)
    local box=make('TextBox',r,{Text=tostring(default),ClearTextOnFocus=false,Position=UDim2.fromOffset(14,43),Size=UDim2.new(1,-28,0,40),
        BackgroundColor3=C.bg,TextColor3=C.text,Font=Enum.Font.GothamMedium,TextSize=14,BorderSizePixel=0,TextXAlignment=Enum.TextXAlignment.Left})
    round(box,9)
    make('UIPadding',box,{PaddingLeft=UDim.new(0,12),PaddingRight=UDim.new(0,10)})
    local border=make('UIStroke',box,{Color=C.line,Thickness=1})
    on(box.Focused,function() border.Color=C.accent end)
    on(box.FocusLost,function()
        task.spawn(function()
            local ok,result=pcall(apply,box.Text)
            border.Color=ok and C.line or C.red
            if not ok then notify(result) elseif result~=nil then notify(result) end
            refreshVisuals()
        end)
    end)
    return box
end
local function numeric(page,title,key,value,low,high)
    local box=field(page,title,value,function(text)
        local n=tonumber(text); assert(n and n==n and n>=low and n<=high and n%1==0,'Нужно целое '..low..'–'..high)
        ready().cfg[key]=n; return 'Значение сохранено'
    end)
    configFields[key]=box
    return box
end
refreshVisuals=function()
    if not alive then return end
    local count=0
    if engine then for _ in pairs(engine.jobs) do count=count+1 end end
    activity.Text=engine and (count>0 and ('Активных действий / '..count) or 'Все действия выключены') or 'Подключение к игре'
    activity.TextColor3=count>0 and C.green or C.muted
    for _,paint in ipairs(paints) do paint() end
end
information(1,'Выбери нужное действие и нажми «Запустить». Активные действия подсвечены. Общая остановка всегда внизу окна.',70)
action(1,'01 · Повтор этапа','Повторять текущий сюжетный этап','Повтор',function() ready():story('repeat') end)
action(1,'02 · Следующий этап','Переходить к следующему открытому этапу','Автопроход',function() ready():story(true) end)
action(1,'Отключить авторежим','Остановить сюжетный авторежим','Выключить',function() ready():story(false) end)
toggle(1,'03 · Повтор после поражения','Автоматически повторить проигранный сюжетный бой',function() return engine and engine.cfg.retries end,function(v) ready().cfg.retries=v end)
numeric(1,'04 · Остановить после побед в этой сессии, 0 = выкл','winLimit',0,0,10000)
local stageBox=numeric(1,'05 · Номер сюжетного этапа','stage',1,1,10000)
local diffBox=numeric(1,'Сложность сюжета','difficulty',1,1,20)
action(1,'Запустить выбранный этап','Проверяет открытие этапа','Начать',function() ready():startStage(); return 'Сервер принял запуск этапа' end)
action(1,'Первый непройденный','Найти первый непройденный этап','Продолжить',function() ready():continueStory(); stageBox.Text=tostring(engine.cfg.stage); diffBox.Text=tostring(engine.cfg.difficulty) end)
local bannerButton
bannerButton=action(2,'06 · Выбор баннера','Выбрать доступный сейчас баннер','Выбрать',function()
    local E=ready(); local options={}
    for _,banner in ipairs(modules.Defs.Banners) do
        if modules.Defs.BannerLive(banner,modules.Clock.Now()) then options[#options+1]={value=banner.id,label=banner.name or banner.id} end
    end
    assert(#options>0,'Нет доступных баннеров')
    choose('Баннер призыва',options,E.cfg.banner,function(id) E.cfg.banner=id; bannerButton.Text=id end)
end)
action(2,'Автопризыв x1','По одному призыву с учётом бюджета','Старт/стоп',function() ready():begin('summon') end)
local targetBox=field(2,'07 · Герой для остановки, внутренний ID','',function(s)
    assert(s=='' or modules.Defs.Chars[s],'Неизвестный ID героя'); ready().cfg.target=s
end)
action(2,'Выбрать цель призыва','Поиск по всем героям игры','Выбрать',function()
    local E=ready(); local options={}
    for key,char in pairs(modules.Defs.Chars) do options[#options+1]={value=key,label=(char.name or key)..'  /  '..key} end
    table.sort(options,function(a,b) return a.label<b.label end)
    choose('Цель призыва',options,E.cfg.target,function(key) E.cfg.target=key; targetBox.Text=key end)
end)
toggle(2,'Остановка по герою','Останавливается, если герой уже есть',function() return engine and engine.cfg.stopTarget end,function(v) ready().cfg.stopTarget=v end)
numeric(2,'08 · Общий бюджет призывов, gems','summonBudget',1000,0,100000000)
numeric(2,'Минимальный остаток gems','gemFloor',0,0,100000000)
local heroBox=field(2,'Герой для crests и улучшений, внутренний ID','',function(s)
    local E=ready(); assert(modules.Defs.Chars[s] and E:data().owned[s]~=nil,'Герой не найден в коллекции'); E.cfg.hero=s
end)
action(2,'Выбрать героя из коллекции','Поиск по своей коллекции','Выбрать',function()
    local E=ready(); local options={}
    for key in pairs(E:data().owned) do
        local char=modules.Defs.Chars[key]
        options[#options+1]={value=key,label=(char and char.name or key)..'  /  '..key}
    end
    assert(#options>0,'Коллекция пуста')
    table.sort(options,function(a,b) return a.label<b.label end)
    choose('Твой герой',options,E.cfg.hero,function(key) E.cfg.hero=key; heroBox.Text=key end)
end)
action(2,'09 · Избранные герои','Локальный список хаба','Добавить',function() ready():wishlist() end)
numeric(2,'10 · Слот команды','slot',1,1,20)
action(2,'Сохранить текущую команду','Сохранить состав в выбранный слот','Сохранить',function() ready():saveTeam(); return 'Сохранение команды отправлено' end)
action(2,'Применить слот','Переключиться на сохранённую команду','Применить',function() ready():loadTeam(); return 'Смена команды отправлена' end)
local scrollButton
scrollButton=action(2,'11 · Тип XP-свитка','Листает свитки, которые есть в сумке','Выбрать',function()
    local E=ready(); local options={}
    for _,scroll in ipairs(modules.Balance.Scrolls) do
        local amount=tonumber((E:data().scrolls or {})[scroll.id]) or 0
        if amount>0 then options[#options+1]={value=scroll.id,label=(scroll.name or scroll.id)..'  /  '..amount} end
    end
    assert(#options>0,'В сумке нет XP-свитков')
    choose('XP-свитки',options,E.cfg.scroll,function(id) E.cfg.scroll=id; scrollButton.Text=id end)
end)
numeric(2,'Целевой уровень, 0 = максимум героя','levelTarget',0,0,10000)
numeric(2,'12 · Бюджет XP-свитков за запуск','scrollBudget',20,0,1000000)
numeric(2,'Минимальный остаток XP-свитков','scrollFloor',0,0,1000000)
action(2,'Прокачка XP-свитками','По одному свитку до цели или лимита','Старт/стоп',function() ready():begin('xp') end)
action(2,'Улучшать дубликатами','Повысить ранг за счёт дубликатов','Старт/стоп',function() ready():begin('dupe') end)
numeric(2,'12 · Минимальный остаток crest tokens','tokenFloor',0,0,1000000)
numeric(2,'Бюджет переброса crest tokens','crestBudget',20,0,1000000)
local gearA=field(2,'13 · ID первого предмета','',function() end)
local gearB=field(2,'ID второго предмета','',function() end)
local comparison=information(2,'Сравнение появится здесь',100)
action(2,'Сравнить снаряжение','Показать характеристики двух предметов','Сравнить',function() comparison.Text=ready():compare(gearA.Text,gearB.Text) end)
action(2,'Показать ID снаряжения','Первые 20 предметов твоей сумки','Показать',function()
    local keys={}; for k in pairs(ready():data().gear or {}) do keys[#keys+1]=tostring(k) end; table.sort(keys)
    local t={}; for i=1,math.min(20,#keys) do t[i]=keys[i] end; comparison.Text=table.concat(t,', ')
end)
numeric(2,'14 · Минимальная редкость crest, ID','rarity',1,1,20)
action(2,'Автопереброс crest','До нужной редкости или лимита токенов','Старт/стоп',function() ready():begin('crest') end)
toggle(2,'15 · Готовность пробуждения','Уведомляет без расхода материалов',function() return engine and engine.cfg.awakeningNotice end,function(v) ready().cfg.awakeningNotice=v end)
action(2,'Пробудить выбранного героя','Пробуждение расходует игровые материалы','Пробудить',function() ready():awaken(); return 'Сервер подтвердил пробуждение' end)
action(3,'16 · Ежедневная награда','Проверка готовности раз в 60 секунд','Старт/стоп',function() ready():begin('daily') end)
action(3,'17 · Задания и достижения','Забирать доступные награды заданий','Старт/стоп',function() ready():begin('quests') end)
action(3,'18 · Автосбор офлайн','Получать ожидающую офлайн-награду','Старт/стоп',function() ready():begin('offline') end)
information(3,'Офлайн-сбор ищет CLAIM/COLLECT в открытом игровом окне. Если кнопка не найдена или неоднозначна, цикл отключается.',66)
action(3,'Показать офлайн-награду','Показать окно офлайн-награды игры','Открыть',function()
    assert(ready():data().offline,'В данных игрока нет ожидающей офлайн-награды')
    local root=RS:FindFirstChild('Client'); local screens=root and root:FindFirstChild('Screens')
    assert(screens,'Нет модуля Screens')
    local api=require(screens); assert(type(api)=='table' and type(api.Use)=='function','Screens API изменился')
    local menus=api.Use('Menus'); assert(type(menus)=='table' and type(menus.Offline)=='function','Menus.Offline недоступен')
    menus.Offline(); return 'Открыто окно офлайн-награды. Сбор не подтверждён'
end)
action(3,'19 · Гильдейская отметка','Забирать ежедневную награду гильдии','Старт/стоп',function() ready():begin('guild') end)
action(3,'Гильдейский пропуск','Берёт доступные награды; ничего не покупает','Старт/стоп',function() ready():begin('guildpass') end)
toggle(3,'20 · Доступные награды','Сообщать о готовых к получению наградах',function() return engine and engine.cfg.rewardNotice end,function(v) ready().cfg.rewardNotice=v end)
local statistics=information(4,'Сессия, сюжетные победы и ресурсы в час\nОжидание данных игрока…',140)
local history=information(4,'Результаты призывов хаба\nИстория пуста. Повторные выпадения учитываются.',120)
numeric(4,'25 · Цель по текущему количеству gems','goal',10000,1,100000000)
local goalLabel=information(4,'Цель / —',44)
local worldStatus=information(4,'Мировой босс / нажми «Обновить»',90)
action(4,'Состояние мирового босса','Запрос WorldBoss(view)','Обновить',function()
    local r=ready():call('WorldBoss','view'); worldStatus.Text='WorldBoss / '..Http:JSONEncode(r):sub(1,450)
end)
local effectsHidden=false
local changedEffects=setmetatable({},{__mode='k'})
local function reduce(object)
    if object:IsA('ParticleEmitter') or object:IsA('Beam') or object:IsA('Trail') then
        if changedEffects[object]==nil then changedEffects[object]=object.Enabled end
        object.Enabled=false
    end
end
local function restoreEffects()
    effectsHidden=false
    for o,value in pairs(changedEffects) do pcall(function() if o.Parent and o.Enabled==false then o.Enabled=value end end); changedEffects[o]=nil end
end
cleanup[#cleanup+1]=restoreEffects
on(workspace.DescendantAdded,function(o) if effectsHidden then pcall(reduce,o) end end)
toggle(5,'26 · Уменьшить эффекты','Частицы, следы и лучи с восстановлением',function() return effectsHidden end,function(v)
    if not v then restoreEffects(); return end
    effectsHidden=true; for _,o in ipairs(workspace:GetDescendants()) do pcall(reduce,o) end
end)
local hiddenGui=setmetatable({},{__mode='k'})
local guiHidden=false
local function restoreGui()
    guiHidden=false
    for o,value in pairs(hiddenGui) do pcall(function() if o.Parent and not o.Enabled then o.Enabled=value end end); hiddenGui[o]=nil end
end
cleanup[#cleanup+1]=restoreGui
toggle(5,'27 · Скрыть интерфейс игры','Временно скрыть игровые окна',function() return guiHidden end,function(v)
    if not v then restoreGui(); return end
    guiHidden=true
    for _,o in ipairs(pg:GetChildren()) do if o~=gui and o:IsA('ScreenGui') then hiddenGui[o]=o.Enabled; o.Enabled=false end end
end)
numeric(5,'Интервал действий, секунды','interval',3,2,60)
numeric(5,'Максимум итераций за запуск','maxCalls',30,1,1000)
field(5,'28 · Размер меню, 70–130%','100',function(s)
    local n=tonumber(s); assert(n and n>=70 and n<=130,'Размер 70–130'); userScale=n; fit()
end)
field(5,'Прозрачность меню, 0–60%','0',function(s)
    local n=tonumber(s); assert(n and n>=0 and n<=60,'Прозрачность 0–60'); opacity=n; panel.BackgroundTransparency=n/100
end)
local env=type(getgenv)=='function' and getgenv() or _G
local wf=type(writefile)=='function' and writefile or env.writefile
local rf=type(readfile)=='function' and readfile or env.readfile
local CONFIG_PATH='AeroPixelSettings_v2.json'
action(5,'29 · Сохранить настройки','Без автоматического запуска действий','Сохранить',function()
    assert(type(wf)=='function','writefile недоступен')
    wf(CONFIG_PATH,Http:JSONEncode({schema=2,config=ready().cfg,userScale=userScale,opacity=opacity}))
    return 'Настройки сохранены в '..CONFIG_PATH
end)
action(5,'Загрузить настройки','Активные действия сначала остановятся','Загрузить',function()
    assert(type(rf)=='function','readfile недоступен')
    local saved=Http:JSONDecode(rf(CONFIG_PATH)); assert(type(saved)=='table' and saved.schema==2 and type(saved.config)=='table','Формат настроек не поддерживается')
    local E=ready(); E:stop()
    for key,value in pairs(saved.config) do
        if type(E.cfg[key])==type(value) and key~='retries' and key~='winLimit' then
            if type(value)=='number' then assert(value==value and value>=0 and value<=100000000,'Повреждённое числовое поле') end
            E.cfg[key]=value
        end
    end
    E.cfg.interval=math.clamp(E.cfg.interval,2,60); E.cfg.maxCalls=math.clamp(math.floor(E.cfg.maxCalls),1,1000)
    userScale=math.clamp(tonumber(saved.userScale) or 100,70,130)
    opacity=math.clamp(tonumber(saved.opacity) or 0,0,60); panel.BackgroundTransparency=opacity/100; fit()
    for key,box in pairs(configFields) do box.Text=tostring(E.cfg[key]) end
    heroBox.Text=E.cfg.hero; targetBox.Text=E.cfg.target
    bannerButton.Text=E.cfg.banner~='' and E.cfg.banner or 'Выбрать'
    scrollButton.Text=E.cfg.scroll~='' and E.cfg.scroll or 'Выбрать'
    return 'Настройки загружены. Автоматизация выключена'
end)
action(5,'30 · Остановить всё','Остановить действия, запущенные хабом','СТОП',function() ready():stop() end)
local debugText=information(5,'Проверка адаптера…',130)
action(5,'Показать параметры и журнал','Текущие значения после загрузки профиля','Показать',function()
    debugText.Text=table.concat(ready().log,'\n'):sub(-700)
end)
action(5,'Досбор офлайн-окна','Только Menus и Menus.Loot','Собрать',function()
    assert(type(wf)=='function','writefile недоступен')
    local decoder=type(decompile)=='function' and decompile or env.decompile
    assert(type(decoder)=='function','decompile недоступен')
    local names={'Client.Screens.Menus','Client.Screens.Menus.Loot'}
    local out={'-- Aero source supplement | placeVersion '..tostring(game.PlaceVersion)}
    local total=0
    for _,path in ipairs(names) do
        if not alive then return end
        notify('Досбор / '..path)
        local object=RS
        for part in path:gmatch('[^.]+') do object=object and object:FindFirstChild(part) end
        if object and object:IsA('ModuleScript') then
            local ok,text=pcall(decoder,object)
            if ok and type(text)=='string' and text~='' then
                total=total+#text
                assert(total<=4*1024*1024,'Досбор превысил 4 МБ')
                out[#out+1]='-- MODULE '..path..'\n'..text
            else out[#out+1]='-- MODULE ERROR '..path..' / '..tostring(text) end
        else out[#out+1]='-- MISSING '..path end
        task.wait()
    end
    local file='AeroOffline_'..tostring(game.PlaceVersion)..'_'..Http:GenerateGUID(false)..'.txt'
    wf(file,table.concat(out,'\n\n'))
    local clip=type(setclipboard)=='function' and setclipboard or env.setclipboard
    if type(clip)=='function' then pcall(clip,file) end
    debugText.Text='Сохранён досбор / '..file
    return 'Пришли файл '..file
end)
local drag,placed
local windowWidth,windowHeight=740,540
local function clampAt(x,y)
    panel.Position=UDim2.fromOffset(math.clamp(x,0,math.max(0,host.AbsoluteSize.X-windowWidth*scale.Scale)),
        math.clamp(y,0,math.max(0,host.AbsoluteSize.Y-windowHeight*scale.Scale)))
end
fit=function()
    local size=host.AbsoluteSize
    if size.X<=0 or size.Y<=0 then return end
    local availableX,availableY=math.max(1,size.X-16),math.max(1,size.Y-16)
    local requested=math.clamp(userScale/100,0.7,1.3)
    -- Keep text legible on short screens by reducing the scroll viewport height.
    scale.Scale=math.max(0.1,math.min(requested,availableX/320,availableY/250))
    windowWidth=math.min(740,availableX/scale.Scale)
    windowHeight=math.min(540,availableY/scale.Scale)
    panel.Size=UDim2.fromOffset(windowWidth,windowHeight)
    compact=windowWidth<620
    local navWidth=compact and 70 or 156
    sidebar.Position=UDim2.fromOffset(12,78)
    sidebar.Size=UDim2.fromOffset(navWidth,windowHeight-156)
    navCaption.Visible=not compact and windowHeight>=440
    local navTop=navCaption.Visible and 36 or 6
    navScroll.Position=UDim2.fromOffset(0,navTop)
    navScroll.Size=UDim2.new(1,0,1,-navTop-54)
    content.Position=UDim2.fromOffset(navWidth+28,78)
    content.Size=UDim2.fromOffset(windowWidth-navWidth-44,windowHeight-156)
    local short=windowHeight<430
    local small=(windowWidth-navWidth-44)<400
    pageTitle.TextSize=compact and 17 or 21
    pageTitle.Size=UDim2.new(small and 1 or 0.45,small and 0 or -8,0,30)
    search.Position=small and UDim2.fromOffset(0,36) or UDim2.new(0.46,0,0,0)
    searchClear.Position=UDim2.new(1,-32,0,small and 40 or 4)
    search.Size=small and UDim2.new(1,0,0,36) or UDim2.new(0.54,0,0,36)
    local pageTop=small and 82 or (short and 46 or 70)
    pageHint.Visible=not short and not small
    emptyLabel.Position=UDim2.fromOffset(0,pageTop+12)
    for i,page in ipairs(pages) do
        page.Position=UDim2.fromOffset(0,pageTop)
        page.Size=UDim2.new(1,0,1,-pageTop)
        tabs[i].Text=compact and ({'Бой','Герои','Дары','Данные','Меню'})[i] or names[i]
        tabs[i].TextSize=compact and 11 or 13
        tabs[i].TextXAlignment=compact and Enum.TextXAlignment.Center or Enum.TextXAlignment.Left
        navPadding[i].PaddingLeft=UDim.new(0,compact and 1 or 12)
        navPadding[i].PaddingRight=UDim.new(0,compact and 1 or 26)
    end
    logButton.Text=compact and 'Лог' or 'Журнал'
    for _,layout in ipairs(rowLayouts) do layout(small) end
    filterRows()
    if not placed then placed=true; clampAt((size.X-windowWidth*scale.Scale)/2,(size.Y-windowHeight*scale.Scale)/2)
    else clampAt(panel.Position.X.Offset,panel.Position.Y.Offset) end
end
on(header.InputBegan,function(input)
    if input.UserInputType==Enum.UserInputType.Touch or input.UserInputType==Enum.UserInputType.MouseButton1 then
        drag={input=input,start=input.Position,x=panel.Position.X.Offset,y=panel.Position.Y.Offset}
    end
end)
on(Input.InputChanged,function(input)
    if drag and (input==drag.input or (drag.input.UserInputType==Enum.UserInputType.MouseButton1 and input.UserInputType==Enum.UserInputType.MouseMovement)) then
        local delta=input.Position-drag.start; clampAt(drag.x+delta.X,drag.y+delta.Y)
    end
end)
on(Input.InputEnded,function(input) if drag and input==drag.input then drag=nil end end)
on(Input.WindowFocusReleased,function() drag=nil end)
on(host:GetPropertyChangedSignal('AbsoluteSize'),fit)
local paintElapsed=0
on(Run.Heartbeat,function(dt)
    paintElapsed=paintElapsed+dt
    if paintElapsed>=0.25 then paintElapsed=0; refreshVisuals() end
end)
fit()
-- Resolve observed modules. Never initialize the game's PlayerData twice.
local function getModule(path)
    local object=RS
    for part in path:gmatch('[^.]+') do object=object and object:FindFirstChild(part) end
    assert(object and object:IsA('ModuleScript'),'Модуль отсутствует / '..path)
    local value=require(object); assert(type(value)=='table','Неверный интерфейс / '..path); return value
end
local function startup()
    notify('Подключение к данным игры…')
    modules={Balance=getModule('Shared.Balance'),Guild=getModule('Shared.Guild'),Defs=getModule('Shared.Defs'),Story=getModule('Shared.Story'),Crests=getModule('Shared.Crests'),
        Meta=getModule('Shared.Meta'),Equip=getModule('Shared.Equip'),Player=getModule('Client.PlayerData'),Clock=getModule('Shared.ServerClock')}
    assert(type(modules.Player.Get)=='function' and type(modules.Player.IsLoaded)=='function','PlayerData API изменился')
    assert(modules.Player.IsLoaded(),'Данные игры ещё не загружены. Перезапусти хаб после загрузки')
    local remotes=RS:FindFirstChild('Remotes'); assert(remotes,'Нет ReplicatedStorage.Remotes')
    local function call(name,...)
        local remote=remotes:FindFirstChild(name); assert(remote and remote:IsA('RemoteFunction'),'Не найден RemoteFunction / '..name)
        return remote:InvokeServer(...)
    end
    local function event(name,...)
        local remote=remotes:FindFirstChild(name); assert(remote and remote:IsA('RemoteEvent'),'Не найден RemoteEvent / '..name)
        remote:FireServer(...)
    end
    local tier=getModule('Client.Screens.BannerUI.Tier')
    local signalFire=type(firesignal)=='function' and firesignal or env.firesignal
    local function offlinePending()
        assert(type(modules.Player.Handle)=='function','PlayerData.Handle недоступен для проверки офлайн-награды')
        local handle=modules.Player.Handle()
        assert(handle and type(handle.Data)=='table','Нет подтверждённой реплики PlayerData')
        local value=handle.Data.offline
        return value~=nil and value~=false and value~=0
    end
    local collectOffline=createOfflineCollector({playerGui=pg,ownGui=gui,fire=signalFire,
        pending=offlinePending,now=os.clock,wait=task.wait,open=function()
            local screens=getModule('Client.Screens')
            assert(type(screens.Use)=='function','Screens.Use недоступен')
            local menus=screens.Use('Menus')
            assert(type(menus)=='table' and type(menus.Offline)=='function','Menus.Offline недоступен')
            menus.Offline()
        end})
    local E=createEngine({data=modules.Player.Get,call=call,event=event,tier=tier.Get,tierId=tier.Id,defs=modules.Defs,
        balance=modules.Balance,guild=modules.Guild,collectOffline=collectOffline,waitForData=modules.Player.WaitForReplyData,
        story=modules.Story,crests=modules.Crests,meta=modules.Meta,equip=modules.Equip,
        serverNow=modules.Clock.Now,now=os.clock,spawn=task.spawn,wait=task.wait})
    if not alive then E:close(); return end
    engine=E; E.onMessage=notify
    E:snapshot()
    local battle=remotes:FindFirstChild('Battle')
    if battle and battle:IsA('RemoteEvent') then on(battle.OnClientEvent,function(kind,data) execute(function() E:result(kind,data) end) end)
    else E:message('Нет Battle — счётчик сюжетных побед и повтор недоступны') end
    debugText.Text='Place version / '..game.PlaceVersion..'\nИсходники / v941 и v947\nОфлайн-сбор через игровое окно; нужен firesignal\nИстория — результаты ответов Roll\nПризывы используют текущий luck tier игры'
    local elapsed=0
    local awakened,notified={},{ }
    on(Run.Heartbeat,function(dt)
        if not alive then return end
        E:tick(); elapsed=elapsed+dt
        if elapsed<1 then return end
        elapsed=0
        local ok,err=pcall(function()
            local s=E:snapshot()
            statistics.Text=string.format('Сессия %02d:%02d\nСюжет: побед %d / поражений %d\nGems %d (изменение/час %+.0f)\nOre %d (изменение/час %+.0f)\nВызовов %d',math.floor(s.seconds/60),math.floor(s.seconds%60),E.wins,E.losses,s.gems,s.gemRate,s.ore,s.oreRate,E.calls)
            history.Text='Результаты призывов хаба\n'..table.concat(E.history,'\n'):sub(-600)
            goalLabel.Text=string.format('Цель %d / %d gems (%.1f%%)',s.gems,E.cfg.goal,math.min(100,s.gems/math.max(1,E.cfg.goal)*100))
            local d=E:data()
            if E.cfg.awakeningNotice then
                for k in pairs(d.owned) do
                    if modules.Defs.CanAwaken(d,k) and not awakened[k] then awakened[k]=true; E:message('Готов к пробуждению / '..k) end
                end
            end
            if E.cfg.rewardNotice then
                for k,v in pairs(modules.Meta.Claimable(d)) do
                    if v and not notified[k] then E:message('Доступна награда / '..k) end
                    notified[k]=v
                end
            end
            for _,paint in ipairs(paints) do paint() end
        end)
        if not ok then notify(err) end
    end)
    notify((game.PlaceVersion==941 or game.PlaceVersion==947) and 'Адаптер загружен. Автоматизация выключена' or ('Версия места '..game.PlaceVersion..' отличается от дампов v941/v947. Совместимость не проверена'))
end
execute(startup)
-- END UI
