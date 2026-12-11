local _, ns = ...

-- The weekly variants are identified by their quest IDs, independent of the realm rotation.
ns.ProgressData = {
    weeklyNPC = 227853,
    weekly = {
        [96075] = { "급구: 검은바위 법률 문서", "In Demand: Blackrock Legal Records", {
            { 272017, "검은바위 첨탑 상층 · 사령관 드라키사스", "Upper Blackrock Spire · General Drakkisath" },
            { 272018, "검은바위 첨탑 하층 · 대군주 웜타라크", "Lower Blackrock Spire · Overlord Wyrmthalak" },
            { 272019, "검은바위 나락 · 제왕 다그란 타우릿산", "Blackrock Depths · Emperor Dagran Thaurissan" },
        } },
        [96076] = { "급구: 고대 엘프 골동품", "In Demand: Ancient Elven Curiosities", {
            { 272020, "혈투의 전장 동쪽 · 칼날바람 알진", "Dire Maul East · Alzzin the Wildshaper" },
            { 272022, "혈투의 전장 서쪽 · 왕자 토르텔드린", "Dire Maul West · Prince Tortheldrin" },
            { 272021, "혈투의 전장 북쪽 · 왕 고르독", "Dire Maul North · King Gordok" },
        } },
        [96087] = { "급구: 역병 기록", "In Demand: Plague Records", {
            { 272023, "스칼로맨스 · 암흑스승 간들링", "Scholomance · Darkmaster Gandling" },
            { 272024, "스트라솔름 · 남작 리븐데어", "Stratholme · Baron Rivendare" },
            { 272025, "스트라솔름 · 성전사 다스로한", "Stratholme · Grand Crusader Dathrohan" },
        } },
        [96088] = { "급구: 티탄 유물", "In Demand: Titan Relics", {
            { 272026, "가라앉은 사원 · 에라니쿠스의 사령", "Temple of Atal'Hakkar · Shade of Eranikus" },
            { 272027, "검은아귀 요새 · 바록스 블릭후프", "Blackmaw Hold · Varrox Bleakhoof" },
            { 272028, "구체자의 정원 · 나나야", "The Shaper's Terrace · Nanaya" },
        } },
    },
    -- Item, required count and tier, for the ticket turn-ins.
    darkmoonItems = {
        { 5134, 5, 1 }, { 11407, 5, 2 }, { 4582, 5, 3 }, { 5117, 5, 4 },
        { 11404, 10, 5 }, { 19933, 10, 5 },
        { 3240, 10, 1 }, { 3486, 7, 2 }, { 3835, 3, 3 }, { 7945, 1, 4 }, { 12644, 8, 5 },
        { 4363, 5, 1 }, { 4375, 7, 2 }, { 9313, 36, 3 }, { 11590, 6, 4 }, { 15994, 6, 5 },
        { 2309, 3, 1 }, { 2314, 3, 2 }, { 5739, 3, 3 }, { 8185, 1, 4 }, { 15564, 8, 5 },
    },
    -- Each tier has a level, a reputation cutoff measured from Neutral, and a ticket reward.
    darkmoonTiers = { { 1, 500, 1 }, { 10, 1100, 4 }, { 20, 1700, 8 }, { 30, 2500, 12 }, { 40, 8999, 20 } },
    darkmoonVendors = {
        { 6, "예브 네블기어", "Yebb Neblegear" }, { 11, "케리 힉스", "Kerri Hicks" },
        { 16, "린링", "Rinling" }, { 21, "크로노스", "Chronos" },
    },
    favorFactions = {
        Alliance = { 2586, "마시 베이커 · 붉은마루 산맥 세갈래 길", "Marcy Baker · Three Corners, Redridge Mountains", 98247 },
        Horde = { 2587, "도키미 · 불모의 땅 십자로 서쪽", "Dokimi · west of the Crossroads, The Barrens", 98248 },
    },
    blackmawIntro = {
        { 86746, "레가쉬의 위협", "The Legashi Threat", "에칼 · 아즈샤라 42.0, 38.8", "Ekkal · Azshara 42.0, 38.8", { 1447, .420, .388 } },
        { 86752, "레이지로어에게 보고", "Report to Rageroar", "에칼 · 아즈샤라 42.0, 38.8", "Ekkal · Azshara 42.0, 38.8", { 1447, .420, .388 } },
        { 86791, "실종된 검은아귀 정찰대", "Missing Blackmaw Scouts", "문지기 레이지로어 · 아즈샤라 42.4, 20.2", "Gatekeeper Rageroar · Azshara 42.4, 20.2", { 1447, .424, .202 } },
    },
    blackmaw = {
        { 86777, "군주 피어드레드", "Master Feardred", "코르사 · 아즈샤라 62.8, 21.6", "Korsa · Azshara 62.8, 21.6", { 1447, .628, .216 } },
        { 86797, "다시 레이지로어에게로", "Return to Rageroar", "코르사 · 아즈샤라 62.8, 21.6", "Korsa · Azshara 62.8, 21.6", { 1447, .628, .216 } },
        { 86798, "나무구렁 지원군", "Timbermaw Reinforcements", "문지기 레이지로어 · 아즈샤라 42.4, 20.2", "Gatekeeper Rageroar · Azshara 42.4, 20.2", { 1447, .424, .202 } },
        { 87346, "대족장 블러드모우", "Chieftain Bloodmaw", "외눈 고른 · 악령의 숲 65.2, 2.6", "Gorn One Eye · Felwood 65.2, 2.6", { 1448, .652, .026 } },
        { 86814, "검은아귀의 역습", "Blackmaw Counter-Offensive", "외눈 고른 · 악령의 숲 65.2, 2.6", "Gorn One Eye · Felwood 65.2, 2.6", { 1448, .652, .026 } },
        { 92065, "검은아귀 탈환", "Blackmaw Reclamation", "문지기 레이지로어 · 아즈샤라 42.4, 20.2", "Gatekeeper Rageroar · Azshara 42.4, 20.2", { 1447, .424, .202 } },
    },
    undermine = { currencyID = 3469, cap = 165, prices = {
        { "REAL_BOX", 5 }, { "REAL_CLASS", 50 }, { "REAL_RING", 75 }, { "REAL_BELT", 100 }, { "REAL_TRINKET", 125 },
    } },
    dungeonKeys = {
        seal = { minimum = 57, reward = 12344, place = "SEAL_NPC", usage = "SEAL_USE",
            steps = {
                { id = 4742, note = "SEAL_FIRST", items = {
                    {12219, 1, "SEAL_UNADORNED"}, {12336, 1, "SEAL_OMOKK"},
                    {12335, 1, "SEAL_VOONE"}, {12337, 1, "SEAL_WYRMTHALAK"},
                } },
                { id = 4743, note = "SEAL_SECOND", items = {{12324, 1}} },
            },
        },
        shadowforge = { minimum = 48, reward = 11000, place = "SHADOWFORGE_NPC", usage = "SHADOWFORGE_USE",
            steps = {
                { id = 3801, note = "SHADOWFORGE_FIRST" },
                { id = 3802, note = "SHADOWFORGE_SECOND", items = {{10999, 1}} },
            },
        },
    },
    argent = {
        faction = 529,
        trinkets = {12846, 13209, 19812},
        stones = {{12840, 20}, {12841, 10}, {12843, 1}},
        camps = {
            Alliance = { 5401, 1422, .430, .836, "ARGENT_ALLIANCE" },
            Horde = { 5405, 1420, .832, .685, "ARGENT_HORDE" },
            neutral = { 5503, 1423, .716, .501, "ARGENT_NEUTRAL" },
        },
    },
    raidOpening = 1796857200,
    -- Pickup, objective and turn-in guidance in Korean and English.
    onyxiaGuide = {
        [4182] = {
            {"불타는 평원 모건의 망루 · 헬렌디스 리버혼", "Helendis Riverhorn at Morgan’s Vigil, Burning Steppes"},
            {"망루 북쪽에서 검은 새끼용 15마리, 검은용혈족 10마리, 검은 고룡족 4마리, 검은 비룡 1마리를 처치하세요. 비슷하게 생긴 용혈족은 퀘스트 목표의 이름을 보고 구분하세요.", "North of Morgan’s Vigil, kill 15 Black Broodlings, 10 Black Dragonspawn, 4 Black Wyrmkin and 1 Black Drake. Check the exact names in the objectives before pulling similar-looking dragonkin."},
            {"모건의 망루 · 헬렌디스 리버혼", "Helendis Riverhorn at Morgan’s Vigil"},
        },
        [4183] = {
            {"불타는 평원 모건의 망루 · 헬렌디스 리버혼", "Helendis Riverhorn at Morgan’s Vigil, Burning Steppes"},
            {"헬렌디스가 준 편지를 붉은마루 산맥 호숫골로 가져가세요.", "Take Helendis’s letter to Lakeshire in Redridge Mountains."},
            {"호숫골 · 집정관 솔로몬", "Magistrate Solomon in Lakeshire"},
        },
        [4184] = {
            {"붉은마루 산맥 호숫골 · 집정관 솔로몬", "Magistrate Solomon in Lakeshire, Redridge Mountains"},
            {"솔로몬의 탄원서를 스톰윈드 왕궁까지 가져가세요.", "Carry Solomon’s plea to Stormwind Keep."},
            {"스톰윈드 왕궁 · 대영주 볼바르 폴드라곤", "Highlord Bolvar Fordragon in Stormwind Keep"},
        },
        [4185] = {
            {"스톰윈드 왕궁 · 대영주 볼바르 폴드라곤", "Highlord Bolvar Fordragon in Stormwind Keep"},
            {"왕궁 안에 있는 여군주 카트라나 프레스톨과 대화한 뒤 볼바르에게 다시 말을 거세요.", "Speak to Lady Katrana Prestor in the keep, then talk to Bolvar again."},
            {"스톰윈드 왕궁 · 대영주 볼바르 폴드라곤", "Highlord Bolvar Fordragon in Stormwind Keep"},
        },
        [4186] = {
            {"스톰윈드 왕궁 · 대영주 볼바르 폴드라곤", "Highlord Bolvar Fordragon in Stormwind Keep"},
            {"볼바르의 명령서를 받아 붉은마루 산맥 호숫골로 돌아가세요.", "Take Bolvar’s decree back to Lakeshire in Redridge Mountains."},
            {"호숫골 · 집정관 솔로몬", "Magistrate Solomon in Lakeshire"},
        },
        [4223] = {
            {"붉은마루 산맥 호숫골 · 집정관 솔로몬", "Magistrate Solomon in Lakeshire, Redridge Mountains"},
            {"불타는 평원 모건의 망루로 돌아가 맥스웰에게 보고하세요.", "Return to Morgan’s Vigil in Burning Steppes and report to Maxwell."},
            {"모건의 망루 · 치안대장 맥스웰", "Marshal Maxwell at Morgan’s Vigil"},
        },
        [4224] = {
            {"불타는 평원 모건의 망루 · 치안대장 맥스웰", "Marshal Maxwell at Morgan’s Vigil, Burning Steppes"},
            {"불타는 평원 북쪽 화염 마루에서 헐렁한 존과 대화해 윈저의 행방을 들으세요.", "Find Ragged John at Flame Crest in northern Burning Steppes and ask him about Windsor."},
            {"모건의 망루 · 치안대장 맥스웰", "Marshal Maxwell at Morgan’s Vigil"},
        },
        [4241] = {
            {"불타는 평원 모건의 망루 · 치안대장 맥스웰", "Marshal Maxwell at Morgan’s Vigil, Burning Steppes"},
            {"5인 파티로 검은바위 나락의 감옥으로 가세요. 대심문관 게르스탄에게서 감옥 열쇠를 얻고, 감방을 열어 윈저와 대화하세요.", "Enter Blackrock Depths with a dungeon party. Loot the Prison Cell Key from High Interrogator Gerstahn and open Windsor’s cell to speak with him."},
            {"검은바위 나락 감옥 · 치안대장 윈저", "Marshal Windsor in the Blackrock Depths prison"},
        },
        [4242] = {
            {"검은바위 나락 감옥 · 치안대장 윈저", "Marshal Windsor in the Blackrock Depths prison"},
            {"윈저의 소식을 맥스웰에게 전하세요. 반납해야 나락에서 다음 퀘스트를 시작하는 쪽지를 얻을 수 있습니다.", "Report Windsor’s news to Maxwell. Turn this in before looking for the note that starts the next quest in Blackrock Depths."},
            {"불타는 평원 모건의 망루 · 치안대장 맥스웰", "Marshal Maxwell at Morgan’s Vigil, Burning Steppes"},
        },
        [4264] = {
            {"검은바위 나락 적에게서 나오는 꼬깃꼬깃한 쪽지 사용", "Use the Crumpled Up Note dropped by enemies in Blackrock Depths"},
            {"‘실망’을 반납한 뒤 검은바위 나락으로 돌아가 적을 처치하세요. 쪽지를 주우면 가방에서 사용해 퀘스트를 시작하세요.", "After turning in Abandoned Hope, return to Blackrock Depths and kill enemies until you loot the note. Use it from your bags to start the quest."},
            {"검은바위 나락 감옥 · 치안대장 윈저", "Marshal Windsor in the Blackrock Depths prison"},
        },
        [4282] = {
            {"검은바위 나락 감옥 · 치안대장 윈저", "Marshal Windsor in the Blackrock Depths prison"},
            {"검은바위 나락의 사령관 앵거포지와 골렘 군주 아젤마크를 처치하고, 각 우두머리에게서 윈저의 단서를 하나씩 주우세요.", "Kill General Angerforge and Golem Lord Argelmach in Blackrock Depths. Loot one piece of Windsor’s lost information from each boss."},
            {"검은바위 나락 감옥 · 치안대장 윈저", "Marshal Windsor in the Blackrock Depths prison"},
        },
        [4322] = {
            {"검은바위 나락 감옥 · 치안대장 윈저", "Marshal Windsor in the Blackrock Depths prison"},
            {"감옥 통로의 적을 먼저 정리한 뒤 호위를 시작하세요. 윈저를 따라가며 감방과 통로에서 덤비는 적을 막고, 탈출 완료가 뜬 뒤에 공략을 마치세요.", "Clear the prison corridors before starting the escort. Stay with Windsor and defeat the attackers around the cells until the escape objective completes."},
            {"불타는 평원 모건의 망루 · 치안대장 맥스웰", "Marshal Maxwell at Morgan’s Vigil, Burning Steppes"},
        },
        [6402] = {
            {"불타는 평원 모건의 망루 · 치안대장 맥스웰", "Marshal Maxwell at Morgan’s Vigil, Burning Steppes"},
            {"스톰윈드 정문으로 가서 종자 로우에게 말을 걸어 윈저를 부르세요. 윈저가 도착하면 대화하세요.", "Speak to Squire Rowe at the gates of Stormwind to call Windsor. Talk to Windsor when he arrives."},
            {"스톰윈드 정문 · 치안대장 윈저", "Marshal Windsor at the gates of Stormwind"},
        },
        [6403] = {
            {"스톰윈드 정문 · 치안대장 윈저", "Marshal Windsor at the gates of Stormwind"},
            {"윈저와 함께 스톰윈드 왕궁까지 이동하세요. 왕궁에서 카트라나 프레스톨의 정체가 드러나는 이벤트가 끝나면 볼바르에게 말을 거세요.", "Follow Windsor into Stormwind Keep. Stay for the event that exposes Katrana Prestor, then speak with Bolvar."},
            {"스톰윈드 왕궁 · 대영주 볼바르 폴드라곤", "Highlord Bolvar Fordragon in Stormwind Keep"},
        },
        [99435] = {
            {"스톰윈드 정문 · 윈저가 이미 출발했다면 종자 로우", "Squire Rowe at the Stormwind gates if Windsor has already left"},
            {"정문에서 왕궁으로 가는 길을 따라 윈저 일행을 따라잡으세요. 왕궁에서 카트라나 프레스톨의 정체가 드러나는 이벤트를 마치세요.", "Follow the route from the gates to the keep to catch up with Windsor. Stay through the event that exposes Katrana Prestor in the keep."},
            {"스톰윈드 왕궁 · 대영주 볼바르 폴드라곤", "Highlord Bolvar Fordragon in Stormwind Keep"},
        },
        [6501] = {
            {"스톰윈드 왕궁 · 대영주 볼바르 폴드라곤", "Highlord Bolvar Fordragon in Stormwind Keep"},
            {"여명의 설원 마즈소릴의 푸른용 동굴 깊숙이 들어가 바닥 문양 위에 올라서세요. 위로 이동하면 할레를 찾으세요.", "Enter the blue-dragon cave in Mazthoril, Winterspring. Step on the rune at the back to reach Haleh above the cave."},
            {"여명의 설원 마즈소릴 · 할레", "Haleh above Mazthoril, Winterspring"},
        },
        [6502] = {
            {"여명의 설원 마즈소릴 · 할레", "Haleh in Mazthoril, Winterspring"},
            {"검은바위 첨탑 상층에서 마지막 우두머리 사령관 드라키사스를 처치하고 검은용 용사의 피를 주우세요. 상층 입구 문은 승천의 인장을 가진 파티원이 열 수 있습니다.", "Kill the last boss, General Drakkisath, in Upper Blackrock Spire and loot the Blood of the Black Dragon Champion. A party member with the Seal of Ascension can open the Upper Spire door."},
            {"여명의 설원 마즈소릴 · 할레에게 피를 반납하고 비룡불꽃 아뮬렛 받기", "Give the blood to Haleh in Mazthoril to receive the Drakefire Amulet"},
        },
        [98325] = {
            {"황야의 땅 카르가스 5.8, 47.6 · 장군 고어투스 (55레벨부터)", "Warlord Goretooth at Kargath, Badlands (5.8, 47.6; level 55+)"},
            {"고어투스와 대화해 카르가스 원정대에 복무하겠다고 하세요. 반납 후 고어투스의 명령서를 받으면 가방에서 사용해 ‘장군의 명령’을 시작하세요.", "Speak to Goretooth about serving the Kargath Expeditionary Force. After turning in, get his command and use it from your bags to start Warlord’s Command."},
            {"카르가스 · 장군 고어투스", "Warlord Goretooth at Kargath"},
        },
        [4903] = {
            {"카르가스에서 받은 장군 고어투스의 명령서를 가방에서 사용", "Use Warlord Goretooth’s Command from your bags after visiting Kargath"},
            {"검은바위 첨탑 하층에서 대군주 오모크, 대장군 부네, 대군주 웜타라크를 처치하세요. 세 우두머리 주변에서 중요한 검은바위 문서도 찾아 챙기세요.", "In Lower Blackrock Spire, kill Highlord Omokk, War Master Voone and Overlord Wyrmthalak. Also pick up the Important Blackrock Documents in one of their areas."},
            {"황야의 땅 카르가스 · 장군 고어투스", "Warlord Goretooth at Kargath, Badlands"},
        },
        [4941] = {
            {"황야의 땅 카르가스 · 장군 고어투스", "Warlord Goretooth at Kargath, Badlands"},
            {"오그리마 지혜의 골짜기에서 아이트리그에게 보고하세요. 대화를 마친 뒤 스랄을 찾아가세요.", "Report to Eitrigg in Orgrimmar’s Valley of Wisdom. Finish his dialogue and then speak to Thrall."},
            {"오그리마 지혜의 골짜기 · 스랄", "Thrall in Orgrimmar’s Valley of Wisdom"},
        },
        [4974] = {
            {"오그리마 지혜의 골짜기 · 스랄", "Thrall in Orgrimmar’s Valley of Wisdom"},
            {"검은바위 첨탑 상층 투기장의 발코니에서 빅터 네파리우스에게 말을 걸어 전투를 시작하세요. 적 무리를 처리한 뒤 나타나는 대족장 렌드 블랙핸드를 처치하고 머리를 주우세요.", "Talk to Victor Nefarius on the balcony above the Upper Blackrock Spire arena to start the waves. Kill Warchief Rend Blackhand when he arrives and loot his head."},
            {"오그리마 지혜의 골짜기 · 스랄", "Thrall in Orgrimmar’s Valley of Wisdom"},
        },
        [6566] = {
            {"오그리마 지혜의 골짜기 · 스랄", "Thrall in Orgrimmar’s Valley of Wisdom"},
            {"스랄에게 말을 걸어 이야기를 끝까지 들으세요. 완료 후 렉사르를 찾는 퀘스트를 받으세요.", "Talk to Thrall and listen to his story. Turn it in and accept the quest to find Rexxar."},
            {"오그리마 지혜의 골짜기 · 스랄", "Thrall in Orgrimmar’s Valley of Wisdom"},
        },
        [6567] = {
            {"오그리마 지혜의 골짜기 · 스랄", "Thrall in Orgrimmar’s Valley of Wisdom"},
            {"잊혀진 땅의 큰길을 따라 순찰하는 렉사르와 미샤를 찾으세요. 렉사르는 이동하므로 길을 따라가며 확인하세요.", "Find Rexxar and Misha patrolling the main road in Desolace. Follow the road since he moves between locations."},
            {"잊혀진 땅 큰길 · 렉사르", "Rexxar on the road in Desolace"},
        },
        [6568] = {
            {"잊혀진 땅 큰길 · 렉사르", "Rexxar on the road in Desolace"},
            {"렉사르의 편지를 서부 역병지대 슬픔의 언덕까지 가져가세요.", "Carry Rexxar’s testament to Sorrow Hill in Western Plaguelands."},
            {"서부 역병지대 슬픔의 언덕 · 마녀 미란다", "Myranda the Hag at Sorrow Hill, Western Plaguelands"},
        },
        [6569] = {
            {"서부 역병지대 슬픔의 언덕 · 마녀 미란다", "Myranda the Hag at Sorrow Hill, Western Plaguelands"},
            {"검은바위 첨탑 상층의 검은용혈족을 처치하고 눈 20개를 모으세요. 다음 단계에 쓸 변장 아뮬렛을 반납 보상으로 받습니다.", "Kill Black Dragonspawn in Upper Blackrock Spire and collect 20 eyes. The turn-in gives the disguise amulet for the next step."},
            {"서부 역병지대 슬픔의 언덕 · 마녀 미란다", "Myranda the Hag at Sorrow Hill, Western Plaguelands"},
        },
        [6570] = {
            {"서부 역병지대 슬픔의 언덕 · 마녀 미란다", "Myranda the Hag at Sorrow Hill, Western Plaguelands"},
            {"먼지진흙 습지대 남쪽 엠버스트라이프의 굴로 가세요. 굴 안에서 미란다가 준 아뮬렛을 사용해 변장한 뒤 엠버스트라이프와 대화하세요.", "Go to Emberstrife’s Den in southern Dustwallow Marsh. Use Myranda’s disguise amulet inside the cave before speaking to Emberstrife."},
            {"먼지진흙 습지대 · 엠버스트라이프", "Emberstrife in Dustwallow Marsh"},
        },
        [6582] = {
            {"먼지진흙 습지대 · 엠버스트라이프 (굴 안에서 변장)", "Emberstrife in Dustwallow Marsh (use the disguise inside the den)"},
            {"여명의 설원 마즈소릴의 스크라이어를 처치하고 해골을 주우세요. 이 단계의 세 해골 시험은 한 번에 받아 원하는 순서로 진행할 수 있습니다.", "Kill Scryer in Mazthoril, Winterspring, and loot the skull. Pick up all three trials in this stage and complete them in any order."},
            {"먼지진흙 습지대 · 변장 후 엠버스트라이프", "Disguise yourself and return to Emberstrife in Dustwallow Marsh"},
        },
        [6583] = {
            {"먼지진흙 습지대 · 엠버스트라이프 (굴 안에서 변장)", "Emberstrife in Dustwallow Marsh (use the disguise inside the den)"},
            {"슬픔의 늪 동쪽, 가라앉은 사원 근처를 돌아다니는 솜누스를 처치하고 해골을 주우세요.", "Find Somnus patrolling near the Sunken Temple in eastern Swamp of Sorrows. Kill the dragon and loot the skull."},
            {"먼지진흙 습지대 · 변장 후 엠버스트라이프", "Disguise yourself and return to Emberstrife in Dustwallow Marsh"},
        },
        [6584] = {
            {"먼지진흙 습지대 · 엠버스트라이프 (굴 안에서 변장)", "Emberstrife in Dustwallow Marsh (use the disguise inside the den)"},
            {"타나리스 시간의 동굴 입구에 있는 크로날리스를 처치하고 해골을 주우세요.", "Kill Chronalis outside the entrance to the Caverns of Time in Tanaris and loot the skull."},
            {"먼지진흙 습지대 · 변장 후 엠버스트라이프", "Disguise yourself and return to Emberstrife in Dustwallow Marsh"},
        },
        [6585] = {
            {"첫 세 해골 시험 반납 후 엠버스트라이프", "Emberstrife after turning in the first three skull trials"},
            {"저습지 동쪽 용아귀 관문 주변의 악트로즈를 처치하고 해골을 주우세요.", "Kill Axtroz around Dragonmaw Gates in the eastern Wetlands and loot the skull."},
            {"먼지진흙 습지대 · 변장 후 엠버스트라이프", "Disguise yourself and return to Emberstrife in Dustwallow Marsh"},
        },
        [6601] = {
            {"먼지진흙 습지대 · 엠버스트라이프", "Emberstrife in Dustwallow Marsh"},
            {"엠버스트라이프가 준 아뮬렛을 잊혀진 땅 큰길을 순찰하는 렉사르에게 가져가세요.", "Bring the amulet Emberstrife gives you to Rexxar, who patrols the road through Desolace."},
            {"잊혀진 땅 큰길 · 렉사르", "Rexxar on the road in Desolace"},
        },
        [6602] = {
            {"잊혀진 땅 큰길 · 렉사르", "Rexxar on the road in Desolace"},
            {"검은바위 첨탑 상층의 마지막 우두머리 사령관 드라키사스를 처치하고 검은용 용사의 피를 주우세요. 상층 입구 문은 승천의 인장을 가진 파티원이 열 수 있습니다.", "Kill the last boss, General Drakkisath, in Upper Blackrock Spire and loot the Blood of the Black Dragon Champion. A party member with the Seal of Ascension can open the Upper Spire door."},
            {"잊혀진 땅 큰길 · 렉사르에게 피를 반납하고 비룡불꽃 아뮬렛 받기", "Give the blood to Rexxar in Desolace to receive the Drakefire Amulet"},
        },
    },
    onyxia = {
        Alliance = { 4182, 4183, 4184, 4185, 4186, 4223, 4224, 4241, 4242, 4264, 4282, 4322, 6402, { any = { 99435, 6403 } }, 6501, 6502 },
        Horde = { 98325, 4903, 4941, 4974, 6566, 6567, 6568, 6569, 6570, { all = { 6582, 6583, 6584 } }, 6585, 6601, 6602 },
    },
}
