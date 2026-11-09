-- ========================================================================
-- Larphub - Tapping Simulator
-- Ultra Simple & Max Performance Auto Tap, Auto Rebirth, Auto Hatch,
-- Auto Golden Pet & Auto Pet Index Reward Collector
-- Built with Aozora UI Library
-- ========================================================================

if not game:IsLoaded() then
    game.Loaded:Wait()
end

-- ------------------------------------------------------------------------
-- Multiple Execution Cleanup
-- ------------------------------------------------------------------------
if getgenv and getgenv().LarphubCleanup then
    pcall(getgenv().LarphubCleanup)
end

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VirtualUser = game:GetService("VirtualUser")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local CollectionService = game:GetService("CollectionService")
local HttpService = game:GetService("HttpService")
local LocalPlayer = Players.LocalPlayer or Players.PlayerAdded:Wait()

-- ------------------------------------------------------------------------
-- 言語: 住んでいる国が日本なら日本語、それ以外は英語
--   (LocalizationService:GetCountryRegionForPlayerAsync。Settings で変えると Larphub/language.txt に保存)
-- ------------------------------------------------------------------------
local Lang = { Code = "ja", Pref = "auto", Dict = nil }
pcall(function()
    if type(isfile) == "function" and type(readfile) == "function" and isfile("Larphub/language.txt") then
        local p = string.lower(tostring(readfile("Larphub/language.txt")))
        Lang.Pref = (string.gsub(p, "%s", ""))
    end
    if Lang.Pref == "ja" or Lang.Pref == "en" then
        Lang.Code = Lang.Pref
        return
    end
    local region = nil
    pcall(function() region = game:GetService("LocalizationService"):GetCountryRegionForPlayerAsync(LocalPlayer) end)
    if type(region) == "string" and region ~= "" then
        Lang.Code = region == "JP" and "ja" or "en"
    else
        local loc = string.lower(tostring(LocalPlayer.LocaleId or ""))
        Lang.Code = string.sub(loc, 1, 2) == "ja" and "ja" or "en"
    end
end)
-- 日本語の文を、英語の時は英訳にする (表に無い物はそのまま)
local function L(s)
    if Lang.Code == "ja" or type(s) ~= "string" then return s end
    local d = Lang.Dict
    return d and d[s] or s
end
Lang.Dict = {
    ["コースから出されてしまいます"] = "Keeps getting kicked out of the course",
    ["鍵がありません"] = "No key",
    ["コースに入れませんでした: "] = "Couldn't enter the course: ",
    ["コースに入れませんでした"] = "Couldn't enter the course",
    ["止めました"] = "Stopped",
    ["コース: チェックポイント %d / %d"] = "Course: checkpoint %d / %d",
    ["チェックポイント %d が見つかりません"] = "Checkpoint %d not found",
    ["チェックポイント %d を受け付けてもらえません (%s)"] = "Checkpoint %d was rejected (%s)",
    ["ゴールが見つかりません"] = "Finish not found",
    ["ゴール前で待機中 (%d 秒)"] = "Waiting at the finish (%ds)",
    ["ゴールできませんでした: "] = "Couldn't finish: ",
    ["ゴールできませんでした"] = "Couldn't finish",
    ["Bouncy Ball License を持っています"] = "You have the Bouncy Ball License",
    ["Slime 集め中 %d / %d (Mushroom の Glow Mushroom を Auto Break で壊しています)"] = "Farming Slime %d / %d (Auto Break on Mushroom's Glow Mushroom)",
    ["Slime %d / %d (Mushroom の Glow Mushroom を壊すと 4 個出ます)"] = "Slime %d / %d (Glow Mushroom on Mushroom drops 4)",
    ["Invisible Toilet で鍵を作りに行きます"] = "Going to the Invisible Toilet to craft the key",
    ["Invisible Toilet へ行きます"] = "Going to the Invisible Toilet",
    ["鍵を作れませんでした: "] = "Couldn't craft the key: ",
    ["Bouncy Ball License を手に入れました"] = "Got the Bouncy Ball License",
    ["失敗しました"] = "Failed",
    ["● 持っています"] = "● owned",
    ["  ·  Slime %d / %d  ·  鍵 %s"] = "  ·  Slime %d / %d  ·  key %s",
    ["Slime 20 個で鍵 → コースを最後まで (Boingo のクエストも進めます)"] = "Key from 20 Slime → finish the course (also does Boingo's quest)",
    ["鍵作りからゴールまで自動"] = "From the key to the finish line, automatically",
    ["足りない時は Auto Break で Glow Mushroom を壊して集める"] = "If short, farm it with Auto Break on Glow Mushrooms",
    ["今はゲーム側で Giveaway がオフです"] = "Giveaways are turned off in the game right now",
    ["ほかの機能が移動中"] = "Another feature is travelling",
    ["場所が見つかりません"] = "Couldn't find the spot",
    ["%d 個飲みました"] = "Drank %d",
    ["効果は続いています"] = "Effects still active",
    ["あげるお菓子がありません"] = "No treats to give",
    ["ペットのレベル上げはまだ解放されていません (橋を渡ると解放)"] = "Pet leveling is locked (cross the bridge to unlock)",
    ["%d 体にあげました"] = "Fed %d pets",
    ["付けているペットは最大レベル"] = "Equipped pets are max level",
    ["開けた: "] = "Opened: ",
    ["付けられる Relic がありません (Mastery で手に入ります)"] = "No relic to equip (earned from Mastery)",
    ["付けています: "] = "Equipped: ",
    ["付けました: "] = "Equipped: ",
    ["付けられませんでした"] = "Couldn't equip",
    ["Auto Hatch が OFF なので待機中"] = "Waiting (Auto Hatch is off)",
    ["これ以上置けません ("] = "Can't place more (",
    ["%d 個置きました"] = "Placed %d",
    ["置いている数: %d / 5"] = "Placed: %d / 5",
    ["Gem が足りない"] = "Not enough gems",
    ["待ち中"] = "Rate limited",
    ["クールダウン中"] = "On cooldown",
    ["やることはありません"] = "Nothing to do",
    ["受け取り"] = "Claimed",
    ["飲んだ数 %d"] = "drank %d",
    ["効果が切れたら飲む"] = "Drink when the effect runs out",
    ["飲むポーション"] = "Potions to drink",
    ["あげた数 %d"] = "fed %d",
    ["付けているペットにお菓子をあげてレベルを上げる"] = "Feed treats to equipped pets to level them",
    ["使うお菓子"] = "Treats to use",
    ["ギフト %d · 卵 %d"] = "gifts %d · eggs %d",
    ["持っているギフトを開ける"] = "Open gifts you own",
    ["Chronos Egg などの限定の卵を開ける"] = "Open exclusive eggs like the Chronos Egg",
    ["開ける卵"] = "Eggs to open",
    ["  ·  置いた Totem %d"] = "  ·  totems placed %d",
    ["選んだ Relic を付けたままにする"] = "Keep the chosen relic equipped",
    ["今いる場所 (卵の前) に Totem を置く"] = "Place totems where you stand (at your egg)",
    ["置く Totem"] = "Totems to place",
    ["同じポーション 3 個を 1 つ上のポーションにする"] = "Merge 3 of a potion into the next tier",
    ["次まで %s"] = "Next in %s",
    ["Lucky Eggs を起動しました"] = "Lucky Eggs activated",
    ["起動できませんでした"] = "Couldn't activate",
    ["読み込めませんでした"] = "Couldn't load",
    ["開催中 %d · 参加中 %d"] = "live %d · joined %d",
    ["効果中 %d:%02d"] = "active %d:%02d",
    ["使えます"] = "ready",
    ["あと %s"] = "in %s",
    ["Heaven のマシンで 10 分間 Luck +50% など (6 時間ごと)"] = "Heaven machine: +50% Luck and more for 10 min (every 6h)",
    ["使えるようになったらマシンを起動しに行く"] = "Go activate the machine when ready",
    ["風船 %d · ブタ %d · 雲の雨 %d"] = "balloons %d · pigs %d · cloud pickups %d",
    ["当てた回数  ·  風船 %d · ブタ %d · 雲 %d 個"] = "hits  ·  balloons %d · pigs %d · clouds %d",
    ["イベント中だけ動きます (Admin イベントなど)"] = "Only works during events (admin events etc.)",
    ["近くの風船を割る"] = "Pop nearby balloons",
    ["近くを飛ぶブタを捕まえる"] = "Catch pigs flying nearby",
    ["雲の上のコインと Gem を拾いに行く"] = "Collect coins and gems on the clouds",
    ["参加した数 %d"] = "joined %d",
    ["開催中の Giveaway に無料で参加 (チケットは使わない)"] = "Join live giveaways for free (no tickets)",
    ["移動できませんでした: "] = "Teleport failed: ",
    ["サーバーを探しています..."] = "Looking for a server...",
    ["空いているサーバーが見つかりません"] = "No open server found",
    ["歩く速さを変える"] = "Change walk speed",
    ["ジャンプの高さを変える"] = "Change jump height",
    ["カメラの向きに飛ぶ (Space で上 / Ctrl・Q で下)"] = "Fly where the camera faces (Space up / Ctrl·Q down)",
    ["空中でも何度でもジャンプ"] = "Jump again in mid-air",
    ["壁をすり抜ける"] = "Walk through walls",
    ["FPS の上限を決める (OFF で上限なし)"] = "Limit FPS (off = unlimited)",
    ["この実行環境では使えません (setfpscap が無い)"] = "Not supported by your executor (no setfpscap)",
    ["画面の 3D を描かない (放置で軽くなる)"] = "Stop drawing 3D (lighter while idle)",
    ["プレイヤー %d / %d"] = "players %d / %d",
    ["放置で切断されないようにする"] = "Don't get kicked for idling",
    ["切断されたら入り直す"] = "Rejoin after a disconnect",
    ["別のサーバーへ移る"] = "Move to another server",
    ["人が少ないサーバーへ移る"] = "Move to a less crowded server",
    ["今のサーバーに入り直す"] = "Rejoin this server",
    ["サーバーの ID をコピー"] = "Copy the server ID",
    ["コピーしました"] = "Copied",
    ["Items タブと同じスイッチ"] = "Same switch as the Items tab",
    ["Events タブと同じスイッチ"] = "Same switch as the Events tab",
    ["Larphub v1.0 をリリースしました"] = "Larphub v1.0 is out",
    ["全部の称号を使えます (自分の画面だけ)。\nゲームの Titles メニューか下の一覧から付けられます。"] = "Every title is usable (only on your screen).\nEquip from the game's Titles menu or the list below.",
    ["持っている称号から付けられます。Unlock All で全部の称号を使えます。"] = "Equip any title you own. Turn on Unlock All to use every title.",
    ["次の Rank: %s  ·  累計コイン %s / %s"] = "Next rank: %s  ·  lifetime coins %s / %s",
    ["全部の称号を使えるように (自分の画面だけ)"] = "Use every title (only on your screen)",
    ["選んだ称号を付ける"] = "Equip the selected title",
    ["%s を付けました (自分の画面だけ)"] = "Equipped %s (only on your screen)",
    ["受け取り済み"] = "Redeemed",
    ["入力済み"] = "Already used",
    ["期限切れ"] = "Expired",
    ["存在しない"] = "Doesn't exist",
    ["無効"] = "Invalid",
    ["混雑中"] = "Rate limited",
    ["送れません"] = "Unavailable",
    ["コードの一覧を読み込み中..."] = "Loading code list...",
    ["入力中: %s"] = "Redeeming: %s",
    ["完了  ·  新しく %d 個受け取り (%s)"] = "Done  ·  %d new redeemed (%s)",
    ["新しいコードはありません"] = "No new codes",
    ["受け取れるコードはありませんでした"] = "No codes could be redeemed",
    ["使えるコードをまとめて入力します。"] = "Redeems every working code at once.",
    ["起動時と 10 分ごとに新しいコードを入力"] = "Redeem new codes on start and every 10 min",
    ["今すぐ全部のコードを試す"] = "Try every code now",
    ["一覧に無いコードを入力"] = "Enter a code that isn't listed",
    ["付けている称号: %s  ·  %d / %d 個"] = "Equipped: %s  ·  %d / %d owned",
    ["Rank が上がったら一番上の Rank を付ける"] = "Equip your highest rank when it goes up",
    ["%s を付けました"] = "Equipped %s",
    ["Extras タブと同じスイッチ"] = "Same switch as the Extras tab",
    ["新しいコードやアップデートは Discord でお知らせします"] = "New codes and updates are announced on Discord",
    ["閉じる"] = "Hide",
    ["招待リンクをコピーしました: "] = "Invite link copied: ",
    ["開けませんでした"] = "Couldn't open",
    ["Discord に参加しよう"] = "Join our Discord",
    ["アップデートやお知らせはここで出します"] = "Updates and news are posted here",
    ["参加する"] = "Join",
    ["あとで"] = "Later",
    ["ペットId#スロット"] = "petId#slot",
    ["%s にいる間は休止 (%s の場所。ポータルで %s へ行くと動きます)"] = "Paused while in %s (%s location. Take the portal to %s to resume)",
    ["敵が出るのを待っています"] = "Waiting for mobs to appear",
    ["Skill Tree のデータを読めませんでした"] = "Couldn't read the Skill Tree data",
    ["プレイヤーデータを読み込み中..."] = "Loading player data...",
    ["SkillTreeService が見つかりません"] = "SkillTreeService not found",
    ["選んだ条件のノードは全部解放済み"] = "All nodes matching your filters are unlocked",
    ["次: %s (%s)"] = "Next: %s (%s)",
    ["次: %s は上限価格 (%s) より高い"] = "Next: %s costs more than the max price (%s)",
    ["次: %s まであと %s %s"] = "Next: %s needs %s more %s",
    ["解放: %s (%s gems)"] = "Unlocked: %s (%s gems)",
    ["サーバーが混んでいるので少し待ちます ("] = "Server is busy, waiting a moment (",
    ["Gem が足りません (%s)"] = "Not enough gems (%s)",
    ["%s を解放できませんでした (%s)"] = "Couldn't unlock %s (%s)",
    ["解放: %s"] = "Unlocked: %s",
    ["エラー: "] = "Error: ",
    ["島が未解放"] = "Island locked",
    ["受け取れる"] = "Ready",
    ["あと %d:%02d:%02d"] = "%d:%02d:%02d left",
    ["TapChestService が見つかりません"] = "TapChestService not found",
    ["まだ受け取れません"] = "Not ready yet",
    ["チェストの場所が分かりません"] = "Chest location unknown",
    ["チェストが見つかりません"] = "Chest not found",
    ["応答がありません"] = "No response",
    ["%s のチェストを受け取り中..."] = "Claiming the %s chest...",
    ["%s: %s coins 受け取り"] = "%s: claimed %s coins",
    ["今受け取れるチェストはありません"] = "No chests ready right now",
    ["%s: %s (1 分後にもう一度)"] = "%s: %s (retrying in 1 min)",
    ["今の加護: なし"] = "Current blessing: none",
    ["今の加護: %s (Tier %s)"] = "Current blessing: %s (Tier %s)",
    ["ShrineService が見つかりません"] = "ShrineService not found",
    ["加護の種類が不正です"] = "Invalid blessing type",
    ["Autumn 島が未解放"] = "Autumn island locked",
    ["Shrine が見つかりません"] = "Shrine not found",
    ["%s を選びに Shrine へ移動中..."] = "Heading to the Shrine to pick %s...",
    ["%s の加護を選びました"] = "Picked the %s blessing",
    ["選べませんでした: %s (30 秒後にもう一度)"] = "Couldn't pick: %s (retrying in 30s)",
    ["選んだ加護が付いています"] = "Your chosen blessing is active",
    ["別の加護が付いています (切り替え OFF)"] = "A different blessing is active (switching OFF)",
    ["**Wave %d** まで  ·  このセッション %d 回  ·  最高 Wave %d"] = "Reached **Wave %d**  ·  %d runs this session  ·  best Wave %d",
    ["受け取る報酬はありません"] = "No rewards to claim",
    ["報酬は手で選んでください (Relic: Manual)"] = "Pick the reward yourself (Relic: Manual)",
    ["新しく付けた"] = "equipped the new one",
    ["今のを残した"] = "kept the current one",
    ["WaveDefence Island が見つかりません"] = "WaveDefence Island not found",
    ["サーバーから返事がありません"] = "No response from the server",
    ["Wave %d に着いたので抜けます"] = "Reached Wave %d, leaving",
    ["Pet Defense へ移動中..."] = "Heading to Pet Defense...",
    ["プレイ中"] = "Playing",
    ["終了: Wave %d まで"] = "Finished: reached Wave %d",
    ["次に遊べるまで待機中"] = "Waiting until you can play again",
    ["開始できませんでした: "] = "Couldn't start: ",
    [" (30 秒後にもう一度)"] = " (retrying in 30s)",
    ["釣り場から遠すぎます"] = "Too far from the fishing spot",
    ["この島がまだ解放されていません"] = "This island isn't unlocked yet",
    ["バケツが空です"] = "The bowl is empty",
    ["先に巻く必要があります"] = "Reel in first",
    ["水の上に投げられませんでした"] = "Couldn't cast onto the water",
    ["投げる距離が遠すぎます"] = "Cast distance too far",
    ["エサがありません"] = "No bait",
    ["その竿はエサがいっぱいです"] = "That rod is full of bait",
    ["竿が台に戻っています"] = "The rod is back in its stand",
    ["少し待ってください"] = "Please wait a moment",
    ["先に指輪を選ぶ必要があります"] = "Pick a ring first",
    ["竿が全部出ています"] = "All rods are out",
    ["応答なし"] = "No response",
    ["Fishing のデータがありません"] = "No fishing data",
    ["FishingConfig を読めません"] = "Couldn't read FishingConfig",
    ["釣り場が見つかりません"] = "Fishing spot not found",
    ["%s がまだ解放されていません"] = "%s isn't unlocked yet",
    ["待機中 (竿が釣っています)"] = "Waiting (rods are fishing)",
    ["付け替えた"] = "equipped",
    ["残した"] = "kept",
    ["Fishing Ring を"] = "Fishing Ring ",
    ["付け替えました"] = "equipped",
    ["見送りました (今の方が良い)"] = "skipped (current one is better)",
    ["Auto Fishing で釣れました"] = "Caught by Auto Fishing",
    ["巻けませんでした: "] = "Couldn't reel: ",
    ["回収できませんでした: "] = "Couldn't collect: ",
    ["投げられませんでした: "] = "Couldn't cast: ",
    ["キャラクター / 釣り場がありません"] = "No character / fishing spot",
    ["釣り場のモデルが見つかりません (Heaven の Heaven Falls)"] = "Fishing spot model not found (Heaven Falls on Heaven)",
    ["竿 %d: %s ×%d  ·  かかった %d%s"] = "Rod %d: %s x%d  ·  hooked %d%s",
    ["  ·  次 %d:%02d"] = "  ·  next %d:%02d",
    ["竿 %d: 空き"] = "Rod %d: empty",
    ["バケツ: %d / %d"] = "Bowl: %d / %d",
    ["指輪: "] = "Ring: ",
    ["エサ: "] = "Bait: ",
    ["なし"] = "none",
    ["バケツを回収しました"] = "Collected the bowl",
    ["釣り場で作業中..."] = "Working at the fishing spot...",
    ["作業しました (%s 件)%s"] = "Done (%s actions)%s",
    ["できませんでした: "] = "Failed: ",
    ["待機中"] = "Waiting",
    ["%s マシンの島 (%s) がまだ解放されていません"] = "%s machine island (%s) isn't unlocked yet",
    ["%s マシンが見つかりません (探した島: %s)"] = "%s machine not found (searched: %s)",
    ["キャラクターがいません"] = "No character",
    ["Honey Pot のマシンが見つかりません (Sky Island)"] = "Honey Pot machine not found (Sky Island)",
    [" が見つかりません"] = " not found",
    ["失敗"] = "Failed",
    ["Auto Diamond で作りました"] = "Made by Auto Diamond",
    ["Auto Rainbow で受け取りました"] = "Claimed by Auto Rainbow",
    ["ギャラリーでペットを選んでください"] = "Pick a pet in the gallery",
    ["使える Golden ペットがありません"] = "No usable Golden pets",
    ["%s が %d/%d 体 (同じペットが %d 体いる)"] = "%s: %d/%d (need %d of the same pet)",
    ["作成中: %s ×%d (%d%%)"] = "Crafting: %s x%d (%d%%)",
    ["失敗: "] = "Failed: ",
    ["ポッドが満杯 (%d/%d)"] = "Pods full (%d/%d)",
    ["使える Diamond ペットがありません"] = "No usable Diamond pets",
    ["%d 体作ったので止めました"] = "Stopped after making %d",
    ["作りました (このセッション %d 回)"] = "Crafted (%d times this session)",
    ["%d 体受け取ったので止めました"] = "Stopped after claiming %d",
    ["作業しました"] = "Done",
    ["Enchant Machine に立つか Auto Hatch 中である必要があります"] = "You need to stand at the Enchant Machine or be auto-hatching",
    ["Gems が足りません"] = "Not enough gems",
    ["1 回の値段が Gems の 10% を超えています (サーバーの決まり)"] = "One roll costs over 10% of your gems (server rule)",
    ["欲しいエンチャントを選んでください"] = "Pick the enchants you want",
    ["別のペットで Auto Enchant が動いています"] = "Auto Enchant is running on another pet",
    ["台にペットが残っています"] = "A pet is still in the enchanter",
    ["今のエンチャントを置き換える確認が必要です"] = "Confirmation needed to replace the current enchant",
    ["このペットは取引中です"] = "This pet is being traded",
    ["このペットは使えません"] = "This pet can't be used",
    ["ペットが見つかりません"] = "Pet not found",
    ["このペットにはそのスロットがありません"] = "This pet doesn't have that slot",
    ["フィルターを保存できません: "] = "Couldn't save filters: ",
    ["%s: 開始できません (%s)"] = "%s: couldn't start (%s)",
    ["%s (スロット %d) を回しています..."] = "Rolling %s (slot %d)...",
    ["%s → %s (%d 回)"] = "%s -> %s (%d rolls)",
    ["**%s** に付きました (スロット %d)  ·  %d 回"] = "Got it on **%s** (slot %d)  ·  %d rolls",
    ["Gems が無くなったので止めました"] = "Stopped: out of gems",
    ["1 回の値段が Gems の 10% を超えたので止めました"] = "Stopped: one roll costs over 10% of your gems",
    ["全部のペットが終わりました (欲しいエンチャント付き)"] = "All pets are done (they have a wanted enchant)",
    ["材料が足りません"] = "Not enough ingredients",
    ["スロットが全部使われています"] = "All slots are in use",
    ["マシンから遠すぎます"] = "Too far from the machine",
    ["まだできていません"] = "Not ready yet",
    ["HoneyPotConfig を読めません"] = "Couldn't read HoneyPotConfig",
    ["3 つとも作っています"] = "All 3 pots are brewing",
    ["Honey Pot から受け取りました"] = "Claimed from the Honey Pot",
    ["受け取れません: "] = "Couldn't claim: ",
    ["作れません: "] = "Couldn't craft: ",
    ["作業しました (%d 件)"] = "Done (%d actions)",
    [" はまだ開いていません"] = " isn't open yet",
    ["他の機能が移動中"] = "Another feature is moving",
    ["出かけています  ·  あと %s"] = "Out on expedition  ·  %s left",
    ["帰ってきました (受け取り待ち)"] = "Back (waiting to claim)",
    ["Expedition から帰ってきました"] = "Back from the Expedition",
    ["送れる島がありません"] = "No island to send to",
    ["クルーにできるペットがいません"] = "No pets available for the crew",
    ["%s へ送れません: %s"] = "Couldn't send to %s: %s",
    ["%s へ %d 体送りました"] = "Sent to %s: %d pets",
    ["合成中  ·  あと %s"] = "Fusing  ·  %s left",
    ["できあがり (受け取り待ち)"] = "Done (waiting to claim)",
    ["Secret Fusion で受け取りました"] = "Claimed from Secret Fusion",
    ["待機中 (Auto Fuse は OFF)"] = "Waiting (Auto Fuse is OFF)",
    ["入れられるシークレットが %d/%d 体"] = "Secrets available: %d/%d",
    ["始められません: "] = "Couldn't start: ",
    ["%d 体で合成を始めました"] = "Started fusing with %d pets",
    ["拾えませんでした: "] = "Couldn't pick up: ",
    ["この世界の星は全部集めました (%d/%d)"] = "All stars in this world collected (%d/%d)",
    ["%d 個拾いました  ·  %d/%d"] = "Picked up %d  ·  %d/%d",
    ["プレイ時間が合計 1 時間になると出てきます (あと %d 分)"] = "Duckies appear after 1 hour of total playtime (%d min left)",
    ["アヒルを呼びました (出てきたら自動で受け取ります)"] = "Called a ducky (it will be claimed automatically)",
    ["受け取りました"] = "Claimed",
    ["World 2 (Time Rift) の解放は OFF"] = "World 2 (Time Rift) unlock is OFF",
    ["World 2 の島の解放は OFF"] = "World 2 island unlock is OFF",
    ["全部解放済み"] = "Everything unlocked",
    ["送れませんでした"] = "Couldn't send",
    ["ポータルが見つかりません"] = "Portal not found",
    ["前の島が必要です"] = "The previous island is required",
    ["着地点が分かりません"] = "Landing point unknown",
    ["島に入ったと判定されませんでした"] = "Wasn't counted as entering the island",
    ["次: %s (World 2 の島。Time Rift にいる時に解放します)"] = "Next: %s (World 2 island. Unlocks while you're in the Time Rift)",
    ["次: %s (World 1 の島。World 1 にいる時に解放します)"] = "Next: %s (World 1 island. Unlocks while you're in World 1)",
    ["Time Rift には %s の解放が必要"] = "Time Rift requires %s to be unlocked",
    ["次: %s  ·  あと %s %s"] = "Next: %s  ·  %s %s more",
    ["%s へ雲を登っています..."] = "Climbing the clouds to %s...",
    ["%s のポータルへ向かっています..."] = "Heading to the %s portal...",
    ["%s を解放しました"] = "Unlocked %s",
    [" を解放しました"] = " unlocked",
    ["Auto Island Unlocker で解放しました"] = "Unlocked by Auto Island Unlocker",
    ["%s を解放できません: %s"] = "Couldn't unlock %s: %s",
    ["このエクスプロイトは HTTP リクエスト (request) に対応していません"] = "This executor doesn't support HTTP requests (request)",
    ["Webhook URL が正しくありません"] = "Invalid Webhook URL",
    ["Webhook URL が正しくありません (https://discord.com/api/webhooks/... の形)"] = "Invalid Webhook URL (should be https://discord.com/api/webhooks/...)",
    ["Larphub からの通知がこのチャンネルに届きます"] = "Larphub notifications will arrive in this channel",
    ["hatch_tracker.lua を読み込めませんでした ("] = "Couldn't load hatch_tracker.lua (",
    ["hatch_tracker.lua の読み込みに失敗: "] = "Failed to load hatch_tracker.lua: ",
    ["hatch_tracker.lua が関数を返しませんでした (URL の中身を確認してください)"] = "hatch_tracker.lua didn't return a function (check the URL content)",
    ["ずっとタップし続ける"] = "Keep tapping all the time",
    ["小さいほど速い"] = "Lower is faster",
    ["Auto Max: 買える一番上"] = "Auto Max: highest affordable",
    ["解放済みのスロット"] = "Unlocked slots",
    ["今リバースできる一番上: slot %d (+%s)"] = "Best rebirth right now: slot %d (+%s)",
    ["次のリバースまで: %s coins"] = "Next rebirth: %s coins",
    ["図鑑の報酬を自動で受け取る"] = "Claim index rewards automatically",
    ["達成したクエストを自動で受け取る"] = "Claim completed quests automatically",
    ["図鑑とクエストの報酬を今すぐ受け取る"] = "Claim index & quest rewards now",
    ["図鑑 %d 種  ·  受け取れるクエスト %d"] = "Index %d species  ·  %d quests claimable",
    ["次の島を自動で解放します。"] = "Unlocks the next island.",
    ["次: %s  ·  雲を登って無料で解放"] = "Next: %s  ·  free by climbing the clouds",
    ["次: %s  ·  %s / %s %s"] = "Next: %s  ·  %s / %s %s",
    ["%s\n解放済み %d / %d  ·  このセッションで %d 個%s"] = "%s\n%d / %d unlocked  ·  %d this session%s",
    ["  ·  最後: "] = "  ·  last: ",
    ["雲を登って島を無料で解放"] = "Climb into islands to unlock them for free",
    ["準備中"] = "Starting",
    ["Climb: 無料 / Buy: お金で解放"] = "Climb: free / Buy: pay to unlock",
    ["登る速さ"] = "Climb speed",
    ["ポータルへ行く速さ"] = "Speed to the portal",
    ["Gem でスキルツリーを自動で解放します。\n"] = "Unlocks skill tree nodes with gems.\n",
    ["買えるものから順に買います。"] = "Buys what it can, in order.",
    ["次に買う: %s (%s %s)"] = "Next to buy: %s (%s %s)",
    ["次: %s  ·  %s"] = "Next: %s  ·  %s",
    ["次: %s (%s gems)  ·  あと %s"] = "Next: %s (%s gems)  ·  %s more",
    ["状況: %s"] = "Status: %s",
    ["このセッションで %d 個解放%s"] = "%d unlocked this session%s",
    ["Gem がたまったら自動で解放"] = "Unlock when you have enough gems",
    ["安い順 / おすすめ順"] = "Cheapest / recommended first",
    ["今買えるものを全部解放"] = "Unlock everything affordable now",
    ["%d 個解放: %s"] = "Unlocked %d: %s",
    ["解放できるものがありません"] = "Nothing to unlock",
    ["買う木"] = "Trees to buy",
    ["買う効果"] = "Effects to buy",
    ["途中のノードも買う"] = "Also buy nodes on the way",
    ["残しておく Gem (例: 500k)"] = "Gems to keep (e.g. 500k)",
    ["数字で入れてください (例: 500k / 2m)"] = "Enter a number (e.g. 500k / 2m)",
    ["これより高い物は買わない (0 = 上限なし)"] = "Max price (0 = no limit)",
    ["数字で入れてください (例: 10m)"] = "Enter a number (e.g. 10m)",
    ["上限より高い"] = "Above max price",
    ["✓ 買える"] = "✓ Affordable",
    ["あと "] = "need ",
    ["解放したら通知"] = "Notify on unlock",
    ["Sky Island と Desert の Tap Chest を自動で受け取ります。"] = "Claims the Sky Island and Desert Tap Chests.",
    ["%s  ·  このセッションで %d 回 / %s coins"] = "%s  ·  %d claims this session / %s coins",
    ["\n状況: "] = "\nStatus: ",
    ["受け取れる時にチェストへ行く"] = "Go to the chest when ready",
    ["終わったら元の場所へ戻る"] = "Return afterwards",
    ["今すぐ受け取る"] = "Claim now",
    ["受け取ったら通知"] = "Notify on claim",
    ["Autumn の Shrine で加護を自動で選びます。\n"] = "Picks a blessing at the Autumn Shrine.\n",
    ["付けている時間で Tier が上がります (10 分 / 25 分)。"] = "Tier rises over time (10 / 25 min).",
    ["加護が無い時に選びに行く"] = "Pick one when none is active",
    ["Luck: 運 / Golden: Golden 確率 / Auto: クリック速度"] = "Luck / Golden chance / auto click speed",
    ["違う加護なら変える (Tier は I に戻る)"] = "Switch if different (Tier resets)",
    ["今すぐ選ぶ"] = "Pick now",
    ["もうその加護が付いています"] = "That blessing is already active",
    ["Shrine へ移動中..."] = "Heading to the Shrine...",
    ["加護を選びました"] = "Blessing picked",
    ["選べませんでした: "] = "Couldn't pick: ",
    ["終わったら元の場所へ戻る"] = "Return afterwards",
    ["島に隠れた Shiny Star を集めます。"] = "Collects the Shiny Stars hidden on islands.",
    ["この世界の星: %d / %d  ·  このセッションで %d 個"] = "Stars in this world: %d / %d  ·  %d this session",
    ["島を回って星を拾う"] = "Visit islands and pick up stars",
    ["アヒルを自動で受け取ります。"] = "Claims Lucky Duckies.",
    ["出てきた %d  ·  受け取った %d  ·  次に呼ぶまで %d:%02d"] = "Seen %d  ·  claimed %d  ·  next call in %d:%02d",
    ["15 分ごとに呼んで受け取る"] = "Call one every 15 min and claim it",
    ["Pet Defense を自動で遊びます。\n"] = "Plays Pet Defense automatically.\n",
    ["攻撃・クリティカル・回収・Relic まで自動。"] = "Attacks, crits, pickups and relics included.",
    ["● Wave %d  ·  ♥ %d  ·  敵 %d%s"] = "● Wave %d  ·  ♥ %d  ·  enemies %d%s",
    ["● 待機中  ·  あと %d:%02d"] = "● Waiting  ·  %d:%02d left",
    ["○ 待機中"] = "○ Waiting",
    ["状況: "] = "Status: ",
    ["このセッション: %d 回  ·  最高 Wave %d  ·  倒した %d  ·  拾った %d"] = "This session: %d runs  ·  best Wave %d  ·  defeated %d  ·  picked up %d",
    ["始める → 遊ぶ → 受け取る をくり返す"] = "Start, play, claim, repeat",
    ["遊んでいる間は自動で攻撃"] = "Auto attack while playing",
    ["このウェーブで抜ける (0 = 最後まで)"] = "Leave at this wave (0 = play to the end)",
    ["Relic の選び方"] = "Relic choice",
    ["今すぐ 1 回遊ぶ"] = "Play one run now",
    ["もう遊んでいます"] = "Already playing",
    ["あと %d:%02d で遊べます"] = "You can play in %d:%02d",
    ["今のゲームを抜ける"] = "Leave the current run",
    ["Relic を受け取る"] = "Claim the relic",
    ["4 秒ごとに 10 倍ダメージ"] = "10x damage every 4s",
    ["落ちた物をすぐ拾う"] = "Pick up drops instantly",
    ["余裕がある時は Golden を狙う"] = "Go for Goldens when safe",
    ["終わったら元の場所へ戻る"] = "Return afterwards",
    ["0.14s が最速"] = "0.14s is the fastest",
    ["Heaven Falls で自動で釣ります。\n"] = "Fishes at Heaven Falls automatically.\n",
    ["巻く・回収・エサ・投げるを必要な時だけ行います。"] = "Reels, collects, baits and casts when needed.",
    ["このセッション: 巻いた %d  ·  回収 %d  ·  投げた %d (いい場所 %d)  ·  買ったエサ %d"] = "This session: reeled %d  ·  collected %d  ·  cast %d (good zones %d)  ·  bait bought %d",
    ["大物: "] = "Big catch: ",
    ["必要な時だけ釣り場へ行く"] = "Go only when needed",
    ["使うエサ"] = "Bait to use",
    ["指輪の選び方"] = "Ring choice",
    ["竿 1 本のエサの数"] = "Bait per rod",
    ["今すぐ 1 回作業する"] = "Work once now",
    ["作業しました (%s 件)"] = "Done (%s actions)",
    ["他の機能が移動中です"] = "Another feature is moving",
    ["無料の Lucky Worm を受け取る"] = "Claim the free Lucky Worm",
    ["まだ"] = "not yet",
    ["Rare / Golden / Lucky の場所を狙う"] = "Aim at Rare / Golden / Lucky zones",
    ["かかった魚を巻く"] = "Reel hooked fish",
    ["この数かかったら巻く"] = "Reel at this many",
    ["バケツを空にする"] = "Empty the bowl",
    ["この割合で回収 (0% で 1 匹から)"] = "Collect at this % (0% = any)",
    ["空いた竿を投げる"] = "Cast empty rods",
    ["エサを足し続ける"] = "Keep adding bait",
    ["使わないエサ"] = "Baits to skip",
    ["ショップに出たら買う"] = "Buy when in the shop",
    ["無料のエサを受け取る"] = "Claim free bait",
    ["終わったら元の場所へ戻る"] = "Return afterwards",
    ["釣り場へ行く最短の間隔"] = "Minimum time between trips",
    ["近くの壊せる物を自動で壊します。"] = "Breaks nearby breakables.",
    ["近くの壊せる物を自動で壊します。"] = "Breaks nearby breakables.",
    ["距離 %d studs  ·  このセッションで %d 個壊した  ·  速度 %s"] = "Distance %d studs  ·  %d broken this session  ·  speed %s",
    ["\n対象 %s%s  ·  Mob が出ている島: %s"] = "\nTargets %s%s  ·  Islands with mobs: %s",
    ["近くに無い時は島を回る"] = "Visit islands when nothing is nearby",
    ["速さ"] = "Speed",
    ["Chest: 宝箱 / Mob: 動く敵"] = "Chest: chests / Mob: moving enemies",
    ["選んだ島の動く敵だけ壊す"] = "Only break mobs on the selected islands",
    ["敵がいる島だけ回る"] = "Only visit islands with mobs",
    ["studs / 秒"] = "studs / sec",
    ["叩く間隔"] = "Hit interval",
    ["探す範囲"] = "Search radius",
    ["壊してから次へ行くまで"] = "Delay before moving to the next one",
    ["対象の上に浮く高さ"] = "Hover height above the target",
    ["1 つにかける最長時間"] = "Max time spent on one target",
    ["卵を自動で開ける"] = "Hatch eggs automatically",
    ["Auto Best: 買える一番いい卵"] = "Auto Best: best affordable egg",
    ["解放済みの卵"] = "Unlocked eggs",
    ["1 回に開ける数"] = "Eggs per hatch",
    ["演出を飛ばす"] = "Skip the animation",
    ["シークレットが出たら Auto Hatch を止める"] = "Stop Auto Hatch when a Secret hatches",
    ["いいペットが出たら通知"] = "Notify on good pets",
    ["以上のレア度 / 選んだレア度"] = "Rarity and up / selected only",
    ["いくつでも選べる"] = "Select as many as you like",
    ["Golden / Shiny も通知"] = "Also notify Golden / Shiny",
    ["ヘッダーをドラッグで移動"] = "Drag the header to move",
    ["位置を元に戻す"] = "Reset position",
    ["このセッションのハッチ記録を消す"] = "Clear this session's hatch stats",
    ["このセッションのハッチ記録をすべて消します"] = "Clears all hatch stats for this session",
    ["一番強いペットを装備する"] = "Equip the strongest pets",
    ["何を基準に選ぶか"] = "What to optimize",
    ["ペットを探検に送ります。"] = "Sends pets on expeditions.",
    ["帰ってきました"] = "Back",
    ["⛵ 出かけていません"] = "⛵ Not on an expedition",
    ["%s\n島 %d/%d クリア  ·  送った %d  ·  受け取った %d%s"] = "%s\nIslands cleared %d/%d  ·  sent %d  ·  claimed %d%s",
    ["受け取って次に送る"] = "Claim and send again",
    ["(ExpeditionMapConfig を読めません)"] = "(Couldn't read ExpeditionMapConfig)",
    ["Next: 未クリアの島から順に"] = "Next: uncleared islands first",
    ["Best Bonus: レア度順 / Level Up: 育成"] = "Best Bonus: by rarity / Level Up: train pets",
    ["パッドを探して移動する"] = "Find the pad and go there",
    ["パッドに着きました"] = "Arrived at the pad",
    ["見つかりませんでした"] = "Not found",
    ["Autumn の Digsite を自動で掘ります (1 時間 10 回)。\n"] = "Digs at the Autumn Digsite (10 per hour).\n",
    ["使い切ったらリセットまで待ちます。"] = "Waits for the reset when out.",
    ["次のリセットまで "] = "Next reset in ",
    ["今すぐ掘れる"] = "Can dig now",
    ["場所: %s  ·  %s\nこのセッションで %d 回成功%s"] = "Location: %s  ·  %s\n%d successful digs this session%s",
    ["Digsite にいる"] = "At the Digsite",
    ["Digsite の外"] = "Outside the Digsite",
    ["掘れる時に Digsite へ行く"] = "Go to the Digsite when ready",
    ["終わったら元の場所へ戻る"] = "Return afterwards",
    ["Digsite へ移動しました"] = "Moved to the Digsite",
    ["Digsite が見つかりません"] = "Digsite not found",
    ["元の場所へ戻る"] = "Go back",
    ["元の場所へ戻りました"] = "Returned to the previous spot",
    ["戻る場所が保存されていません"] = "No saved return spot",
    ["真ん中を狙う"] = "Aim for the center",
    ["掘れた時のポップアップを自動で閉じる"] = "Close the dig popup automatically",
    ["1 ラウンドごとの待ち時間"] = "Wait time per round",
    ["止まった時に使う"] = "Use if stuck",
    ["掘るのをキャンセルしました"] = "Dig cancelled",
    ["まだありません"] = "None yet",
    ["マシンを自動で使います。"] = "Runs the machines automatically.",
    ["空き %d"] = "free %d",
    ["%s %d/%d 体"] = "%s %d/%d",
    ["ペットを選んでください"] = "Pick a pet",
    ["%d 体作れる (%d 種類)"] = "%d can be made (%d species)",
    ["作れません (一番多い %s が %d/%d 体)"] = "Can't make any (most: %s %d/%d)",
    ["普通のペットがいません"] = "No normal pets",
    ["👑 %s  ·  作った %d"] = "👑 %s  ·  made %d",
    ["💎 %s  ·  成功 %d"] = "💎 %s  ·  success %d",
    ["🌈 %s  ·  受け取り %d  ·  %s"] = "🌈 %s  ·  claimed %d  ·  %s",
    ["ポッド空き"] = "pods free",
    ["🧬 %s  ·  受け取り %d%s"] = "🧬 %s  ·  claimed %d%s",
    ["同じペットで Golden を作る"] = "Make Goldens from duplicates",
    ["All: 全部 / Selected: 選んだペット"] = "All: everything / Selected: chosen pet",
    ["6 体で 100%。少ないと失敗して無くなる"] = "6 = 100%. Fewer can fail and lose pets",
    ["この数で止める (0 = 止めない)"] = "Stop at this many (0 = never)",
    ["今作れる分を全部作る"] = "Craft all now",
    ["%d 体作りました (%d 種類)"] = "Made %d (%d species)",
    ["同じペットが %d 体いりません"] = "Need %d of the same pet",
    ["Golden Machine が見つかりません"] = "Golden Machine not found",
    ["同じ Golden で Diamond を作る"] = "Make Diamonds from Goldens",
    ["5 体で 100%。少ないと失敗して無くなる"] = "5 = 100%. Fewer can fail and lose pets",
    ["移動できませんでした"] = "Couldn't move",
    ["同じ Diamond で Rainbow を作る"] = "Make Rainbows from Diamonds",
    ["5 体 30 秒 / 4 体 1 時間 / 3 体 2.5 時間 / 2 体 5 時間"] = "5: 30s / 4: 1h / 3: 2.5h / 2: 5h",
    ["この数で止める (0 = 止めない)"] = "Stop at this many (0 = never)",
    ["(HoneyPotConfig を読めません)"] = "(Couldn't read HoneyPotConfig)",
    ["できたら受け取って次を作る"] = "Claim and brew again",
    ["材料は Break の Mob から出る"] = "Ingredients come from Break mobs",
    ["できたら受け取る"] = "Claim when done",
    ["⚠ 入れたペットは無くなります。鍵付き・装備中は使いません"] = "⚠ Inserted pets are lost. Locked / equipped pets are never used",
    ["4 体がおすすめ"] = "4 recommended",
    ["(EnchantConfig を読めません)"] = "(Couldn't read EnchantConfig)",
    ["装備するか Golden を作る"] = "Equip pets or make Goldens",
    ["欲しいエンチャントが付くまで回します。"] = "Rolls until you get a wanted enchant.",
    ["残り %d 体  ·  付いた %d  ·  %d 回  ·  Gems %s"] = "%d pets left  ·  got %d  ·  %d rolls  ·  Gems %s",
    ["最後: "] = "Last: ",
    ["付くまで回す → 次のペット"] = "Roll until it hits -> next pet",
    ["どれか 1 つが付いたら止まる"] = "Stops when any one of them hits",
    ["スロット 2 は 2 つ持てるペットだけ"] = "Slot 2 is only for pets with two slots",
    ["○ URL を入れてください"] = "○ Enter a webhook URL",
    ["! 保存した URL の形が正しくありません"] = "! The saved URL format is invalid",
    ["Discord に通知を送る"] = "Send notifications to Discord",
    ["貼り付けて Enter"] = "Paste and press Enter",
    ["URL を保存しました ("] = "URL saved (",
    ["URL の形が正しくありません (https://discord.com/api/webhooks/...)"] = "Invalid URL format (https://discord.com/api/webhooks/...)",
    ["保存した Webhook URL を消す"] = "Clear the saved Webhook URL",
    ["URL を消しました"] = "URL cleared",
    ["テストを送る"] = "Send a test",
    ["Discord にテストを送りました"] = "Sent a test to Discord",
    ["このレア度以上で送る"] = "Send at this rarity and up",
    ["Golden / Shiny も送る"] = "Also send Golden / Shiny",
    ["シークレットの時にメンションする"] = "Mention on Secrets",
    ["空なら @everyone"] = "Empty = @everyone",
    ["まとめを定期的に送る"] = "Send a summary regularly",
    ["Enable Webhook と URL を先に設定してください"] = "Set Enable Webhook and the URL first",
    ["サマリーを送ります"] = "Sending summary",
    ["Auto Golden が終わった時"] = "When Auto Golden finishes",
    ["ユーザー名を入れる"] = "Include your username",
    ["今いる世界の外へは移動しない"] = "Don't travel outside the current world",
    ["キーの割り当て"] = "Keybinds",
    ["スイッチを右クリックしてキーを押すと割り当て。\n"] = "Right-click a toggle and press a key to bind.\n",
    ["外す時は札を右クリック → Backspace。\n"] = "To remove: right-click the tag, then Backspace.\n",
    ["Esc でキャンセル。"] = "Esc cancels.",
    ["キーを全部外す"] = "Remove all keybinds",
    ["%d 個のキーを外しました"] = "Removed %d keybinds",
    ["Ctrl + K でも開ける"] = "Also opens with Ctrl + K",
    ["全部止めて閉じる"] = "Stop everything and close",
    ["Farm タブと同じスイッチ"] = "Same switch as the Farm tab",
    ["Skills タブと同じスイッチ"] = "Same switch as the Skills tab",
    ["Bonus タブと同じスイッチ"] = "Same switch as the Bonus tab",
    ["Minigames タブと同じスイッチ"] = "Same switch as the Minigames tab",
    ["Craft タブと同じスイッチ"] = "Same switch as the Craft tab",
    ["Enchant タブと同じスイッチ"] = "Same switch as the Enchant tab",
    ["Pets タブと同じスイッチ"] = "Same switch as the Pets tab",
    ["Hatch タブと同じスイッチ"] = "Same switch as the Hatch tab",
    ["Break タブと同じスイッチ"] = "Same switch as the Break tab",
    ["ファーム"] = "FARM",
    ["ペット"] = "PETS",
    ["ワールド"] = "WORLD",
    ["システム"] = "SYSTEM",
    ["言語を変えました。スクリプトを入れ直すと反映されます"] = "Language changed. Re-execute the script to apply it",
    ["表示する言語 (変えたら入れ直し)"] = "Display language (re-execute after changing)",
}

-- UI は下で作るが、上の関数からも参照するので先に宣言しておく
-- (local 宣言より前に書いた関数から参照すると、グローバル扱いになり常に nil になるため)
local Acon, Aozora, Window
local HatchHUD = nil
local Webhook = nil
-- Tap Chest / Shrine などで遠くへ移動している間は true (他の自動機能は移動しない)
local Travel = { Busy = false }
-- Auto Hatch の状態 (Toggle は UI のスイッチ)
local Hatch = {
    Toggle = nil,
    Enabled = false,
    Mode = "Auto Best",
    SelectedEgg = "Basic",
    Count = 1,
    Seq = 0,
    SkipAnim = false,
    LastEggCount = 0,
}

-- まとまった処理は run(function() ... end) の中に書く。
-- Luau は 1 つの関数で使える local が 200 個までで、do ... end の中の local も本体の数に入るため、
-- 関数にして別枠にする
local function run(fn)
    return fn()
end

-- 再実行・終了時にまとめて切断するイベント接続
local connections = {}
local function track(conn)
    if conn then
        table.insert(connections, conn)
    end
    return conn
end

-- ゲームのモジュールの関数は別スレッドで呼ぶ。
-- (ゲームのコードを同じスレッドで呼ぶと、そのスレッドの権限が下がったままになることがあり、
--  その後スクリプトの UI に触ると「lacking capability Plugin」で失敗するため)
local function isolated(fn, ...)
    local args = table.pack(...)
    local out = nil
    task.spawn(function()
        out = table.pack(pcall(fn, table.unpack(args, 1, args.n)))
    end)
    if out == nil then
        -- 関数が待ちに入った時だけ、こちらも少し待つ
        local started = os.clock()
        while out == nil and os.clock() - started < 10 do
            task.wait()
        end
    end
    if out and out[1] then
        return table.unpack(out, 2, out.n)
    end
    return nil
end

-- UI の操作 (通知・スイッチの切り替えなど) は、起動時に作ったループの中でまとめて行う。
-- (サーバーとのやり取りやゲームのコードを待ったスレッドは権限が下がっていることがあり、
--  そのまま UI に触ると「[Aozora] callback error: lacking capability Plugin」になるため)
local uiJobs = {}
local function onUi(fn)
    table.insert(uiJobs, fn)
end

-- ウィンドウが無い時でも安全に通知を出す (どのスレッドから呼んでもよい)
local function notify(o)
    onUi(function()
        if Window and Window.Notify then
            Window:Notify(o)
        end
    end)
end

-- ------------------------------------------------------------------------
-- Remotes Initialization
-- ------------------------------------------------------------------------
local RemoteServices = ReplicatedStorage:WaitForChild("RemoteServices", 15)

-- ゲームの Remote (local の数を節約するため 1 つのテーブルにまとめている)
local Remotes = {
    Tap = nil,
    Rebirth = nil,
    EggHatch = nil,
    EggHatchResult = nil,
    ForcedHatchResult = nil,
    MachineCraft = nil,
    MachineResult = nil,
    IndexClaim = nil,
    IndexClaimAll = nil,
    ClaimQuest = nil,
}
local Dig = {
    Enabled = false,
    AutoTeleport = true,
    PerfectHits = true,
    AutoReturn = false,
    Delay = 0.2,
    AutoClosePopup = true,
    Status = "Idle",
    TotalWon = 0,
    Items = {},
    SavedCFrame = nil,
    Active = false,
    Toggle = nil,
    Teleport = nil,
    IsAtSite = nil,
    GetAllowance = nil,
    BeginRemote = nil,
    HitRemote = nil,
    CancelRemote = nil,
    EndedRemote = nil,
    Config = nil,
    World = nil,
    RewardPopup = nil,
}

local PetEquip = {
    Enabled = false,
    Mode = "Clicks",
    Interval = 10,
    OnHatch = true,
    OnGolden = true,
    LastTime = 0,
    Toggle = nil,
    EquipNow = nil,
    UnequipAll = nil,
    ActionRemote = nil,
    ResultRemote = nil,
}

-- Auto Skill Tree の状態 (Gem で Skill Tree のノードを解放する)
local Skill = {
    Enabled = false,
    Order = "Cheapest",          -- "Cheapest" | "Recommended"
    Trees = { Main = true, Clicking = true, Pets = true, Eggs = true, Fishing = true, ["Time Rift"] = true },
    Groups = {},                 -- [効果のグループ名] = false で買わない (無いものは買う)
    BuyPaths = true,             -- 欲しいノードの手前のノードも買う
    Reserve = 0,                 -- 残しておく Gem
    MaxPrice = 0,                -- これより高いノードは買わない (0 = 上限なし)
    Interval = 2,
    NotifyOnBuy = true,
    UnlockRemote = nil,          -- SkillTreeService.RF.Unlock
    Status = "idle",
    LastBought = nil,
    Bought = 0,
    Failed = {},                 -- [ノード名] = この時刻まで飛ばす
    Toggle = nil,
}

-- Auto Tap Chest / Auto Shrine の状態
local Claims = {
    ChestEnabled = false,
    ChestReturn = true,          -- 受け取ったら元の場所へ戻る
    NotifyChest = true,
    ChestStatus = "idle",
    ChestCount = 0,
    ChestCoins = 0,
    ChestRetryAt = {},           -- [チェスト Id] = この時刻までは試さない
    ChestRemote = nil,           -- TapChestService.RF.Claim
    ShrineEnabled = false,
    ShrineChoice = "Luck",       -- "Luck" | "Golden" | "AutoClicker"
    ShrineSwitch = false,        -- 別の加護が付いていたら変える
    ShrineReturn = true,
    ShrineStatus = "idle",
    ShrineRemote = nil,          -- ShrineService.RF.Choose
}

-- Auto Pet Defense (闘技場のウェーブ防衛) の状態
local Defense = {
    AutoStart = false,           -- 島へ行って始める → 遊ぶ → 報酬、をくり返す
    AutoAttack = true,           -- 遊んでいる間は自動で攻撃 (自分で始めた時も)
    AutoCrit = true,
    CollectDrops = true,
    HuntGolden = true,
    AttackInterval = 0.14,       -- ゲーム本体と同じ最速の間隔
    LeaveAtWave = 0,             -- 0 = 負けるまで続ける
    RelicMode = "Best Tier",
    ReturnAfter = true,
    Active = false,
    Hearts = 0,
    Wave = 0,
    Kills = 0,
    Drops = 0,
    Runs = 0,
    BestThisSession = 0,
    LastResult = nil,
    LastRelic = nil,
    Status = "idle",
    CooldownUntil = 0,
    GameOverAt = 0,
    LastEventAt = 0,
    AttackToggle = nil,
    Remotes = {},                -- ColosseumService.RF の関数
    Events = {},                 -- ColosseumService.RE のイベント
}

-- Auto Fishing (Heaven Falls の釣り) の状態
local Fishing = {
    Enabled = false,
    AutoReel = true,
    ReelAt = 1,                  -- この数かかったら巻きに行く
    AutoCollect = true,
    CollectAt = 0,               -- バケツがこの割合で回収 (0 = 1 匹でもいたら)
    AutoCast = true,
    KeepLoaded = true,
    LoadTarget = 50,             -- 竿 1 本に入れておくエサの数
    AimZones = true,
    BaitMode = "Best Luck",      -- "Best Luck" | "Fastest" | "Save Rare"
    UseBaits = {},               -- [エサ] = false なら使わない
    BuyBaits = {},               -- [エサ] = true ならショップで買う
    RingMode = "Best",
    AutoGift = true,
    ReturnAfter = true,
    Interval = 30,
    Status = "idle",
    Reeled = 0,
    Collected = 0,
    Casts = 0,
    ZoneHits = 0,
    Bought = 0,
    LastRing = nil,
    LastBig = nil,
    Remotes = {},                -- FishingService.RF の関数
}

-- Auto Diamond / Auto Rainbow の状態 (マシン共通の移動もここ)
local Machines = {
    Diamond = {
        Enabled = false, Mode = "All Pets", Selected = nil, PerCraft = 5, KeepOne = false,
        KeepEquipped = false, ProtectSecrets = true, GoToMachine = true, ReturnAfter = true,
        Delay = 0.4, Crafted = 0, Status = "idle",
    },
    Rainbow = {
        Enabled = false, Mode = "All Pets", Selected = nil, PerFuse = 5, KeepOne = false,
        KeepEquipped = false, ProtectSecrets = true, UseWhatIHave = false, AutoClaim = true,
        GoToMachine = true, ReturnAfter = true, Interval = 10, Started = 0, Status = "idle",
    },
    DiamondMade = 0,             -- 成功して Diamond になった数
    RainbowMade = 0,             -- 受け取った Rainbow の数
    ResultSeq = 0,
    LastResult = nil,
    LastError = nil,
}

-- Auto Enchant の状態
local Enchant = {
    Enabled = false,
    Targets = {},                -- [エンチャント名] = true
    PetMode = "Equipped Pets",   -- "Equipped Pets" | "Selected Pet"
    SelectedPet = nil,
    Slot = "Slot 1",             -- "Slot 1" | "Slot 2" | "Both"
    ReplaceRare = false,
    GoToMachine = true,
    SkipWhenHatching = true,
    ReturnAfter = true,
    MaxMinutes = 30,
    RetrySeconds = 60,
    Done = {},                   -- ["ペットId#スロット"] = 理由
    Busy = false,
    Rolls = 0,
    Matched = 0,
    StopSeq = 0,
    LastStop = nil,
    LastRoll = nil,
    LastResult = nil,
    LastEventAt = 0,
    Status = "idle",
    Remotes = {},
}

-- Auto Honey Pot の状態
local Honey = {
    Enabled = false,
    Recipes = {},                -- [レシピ] = true
    Priority = "List Order",
    Amount = 100,
    MinAmount = 1,
    AutoClaim = true,
    AutoCraft = true,
    ReturnAfter = true,
    Interval = 15,
    Claimed = 0,
    Crafted = 0,
    LastClaim = nil,
    Status = "idle",
    Remotes = {},
}

-- Expedition / Secret Fusion / Shiny Stars / Lucky Ducky の状態
local Extra = {
    Expedition = {
        Enabled = false, AutoSend = true, AutoCollect = true,
        IslandMode = "Next Island",   -- "Next Island" | "Selected"
        Selected = nil,
        CrewMode = "Best Bonus",      -- "Best Bonus" | "Level Up"
        CrewSize = 5, UseEquipped = false, GoToPad = true, ReturnAfter = true, Interval = 30,
        Sent = 0, Collected = 0, Last = nil, Status = "idle", Remotes = {},
    },
    Fusion = {
        Enabled = false, AutoClaim = true, AutoStart = false, Inputs = 4,
        KeepOne = true, UseEquipped = false, UseEnchanted = false, GoToMachine = true, ReturnAfter = true, Interval = 30,
        Started = 0, Claimed = 0, Last = nil, Status = "idle", Remotes = {},
    },
    Stars = { Enabled = false, SearchIslands = true, ReturnAfter = true, Interval = 300, Collected = 0, Failed = {}, Status = "idle", Remote = nil },
    Ducky = { Enabled = false, Claimed = 0, Status = "idle", Spawn = nil, Remote = nil, Nudge = nil, LastNudge = 0, Seen = 0 },
    Islands = {
        Enabled = false, World = true, Rift = true, GoToPortal = true, ReturnAfter = true, Reserve = 0, Interval = 5,
        Method = "Climb",            -- "Climb" = 雲を登って島に入る (無料) / "Walk" = ポータルで買う / "Direct" = その場で買う
        TweenSpeed = 80, ClimbSpeed = 50, TweenAll = false, EncSeq = 0, LastEnc = nil,
        Unlocked = 0, Last = nil, LastResult = nil, ResultSeq = 0, Status = "idle", Remotes = {},
    },
}

if RemoteServices then
    local TapService = RemoteServices:WaitForChild("TapService", 10)
    if TapService then
        local RE = TapService:WaitForChild("RE", 10)
        if RE then
            Remotes.Tap = RE:WaitForChild("TapRequested", 10)
        end
    end

    local RebirthService = RemoteServices:WaitForChild("RebirthService", 10)
    if RebirthService then
        local RE = RebirthService:WaitForChild("RE", 10)
        if RE then
            Remotes.Rebirth = RE:WaitForChild("RebirthRequested", 10)
        end
    end

    local EggService = RemoteServices:WaitForChild("EggService", 10)
    if EggService then
        local RE = EggService:WaitForChild("RE", 10)
        if RE then
            Remotes.EggHatch = RE:WaitForChild("EggHatchRequested", 10)
            Remotes.EggHatchResult = RE:FindFirstChild("EggHatchResult")
            Remotes.ForcedHatchResult = RE:FindFirstChild("ForcedHatchResult")
        end
    end

    local MachineService = RemoteServices:WaitForChild("MachineService", 10)
    if MachineService then
        local RE = MachineService:WaitForChild("RE", 10)
        if RE then
            Remotes.MachineCraft = RE:WaitForChild("MachineCraftRequested", 10)
            Remotes.MachineResult = RE:WaitForChild("MachineCraftResult", 5)
        end
    end

    local PetIndexService = RemoteServices:WaitForChild("PetIndexService", 10)
    if PetIndexService then
        local RE = PetIndexService:WaitForChild("RE", 10)
        if RE then
            Remotes.IndexClaim = RE:WaitForChild("RewardClaimRequested", 10)
            Remotes.IndexClaimAll = RE:FindFirstChild("ClaimAllRequested")
        end
    end

    local QuestService = RemoteServices:WaitForChild("QuestService", 10)
    if QuestService then
        local RF = QuestService:WaitForChild("RF", 10)
        if RF then
            Remotes.ClaimQuest = RF:WaitForChild("ClaimQuest", 10)
        end
    end

    local DigService = RemoteServices:WaitForChild("DigService", 10)
    if DigService then
        local RF = DigService:WaitForChild("RF", 10)
        if RF then
            Dig.BeginRemote = RF:WaitForChild("Begin", 10)
            Dig.HitRemote = RF:WaitForChild("Hit", 10)
            Dig.CancelRemote = RF:WaitForChild("Cancel", 10)
        end
        local RE = DigService:WaitForChild("RE", 10)
        if RE then
            Dig.EndedRemote = RE:WaitForChild("Ended", 10)
        end
    end

    local PetService = RemoteServices:WaitForChild("PetService", 10)
    if PetService then
        local RE = PetService:WaitForChild("RE", 10)
        if RE then
            PetEquip.ActionRemote = RE:WaitForChild("PetActionRequested", 10)
            PetEquip.ResultRemote = RE:FindFirstChild("PetActionResult")
        end
    end

    local TapChestService = RemoteServices:WaitForChild("TapChestService", 10)
    if TapChestService then
        local RF = TapChestService:WaitForChild("RF", 10)
        if RF then
            Claims.ChestRemote = RF:WaitForChild("Claim", 10)
        end
    end

    local ShrineService = RemoteServices:WaitForChild("ShrineService", 10)
    if ShrineService then
        local RF = ShrineService:WaitForChild("RF", 10)
        if RF then
            Claims.ShrineRemote = RF:WaitForChild("Choose", 10)
        end
    end

    local ColosseumService = RemoteServices:WaitForChild("ColosseumService", 10)
    if ColosseumService then
        local RF = ColosseumService:WaitForChild("RF", 10)
        if RF then
            for _, name in ipairs({ "StartWaveDefense", "AttackOpponent", "CriticalAttackOpponent", "CollectDrop",
                "EndWaveDefense", "ClaimMinigameReward", "ReturnFromArena" }) do
                Defense.Remotes[name] = RF:WaitForChild(name, 5)
            end
        end
        local RE = ColosseumService:WaitForChild("RE", 10)
        if RE then
            for _, name in ipairs({ "WaveDefenseOpponentSpawned", "WaveDefenseOpponentDefeated", "WaveDefensePetShot",
                "WaveDefenseHeartLost", "WaveDefenseWaveStarting", "WaveDefenseWaveComplete", "WaveDefenseGameOver" }) do
                Defense.Events[name] = RE:WaitForChild(name, 5)
            end
        end
    end

    local FishingService = RemoteServices:WaitForChild("FishingService", 10)
    if FishingService then
        local RF = FishingService:WaitForChild("RF", 10)
        if RF then
            for _, name in ipairs({ "Cast", "Reel", "Collect", "ClaimRing", "SetLoad", "Remove", "Buy", "ClaimGift" }) do
                Fishing.Remotes[name] = RF:WaitForChild(name, 5)
            end
        end
    end

    local EnchantService = RemoteServices:WaitForChild("EnchantService", 10)
    if EnchantService then
        local RF = EnchantService:WaitForChild("RF", 10)
        if RF then
            for _, name in ipairs({ "Enchant", "Resolve", "SetFilters", "AutoStart", "AutoStop", "Claim", "GetState" }) do
                Enchant.Remotes[name] = RF:WaitForChild(name, 5)
            end
        end
        local RE = EnchantService:WaitForChild("RE", 10)
        if RE then
            Enchant.Remotes.AutoEvent = RE:WaitForChild("AutoEvent", 5)
        end
    end

    local HoneyPotService = RemoteServices:WaitForChild("HoneyPotService", 10)
    if HoneyPotService then
        local RF = HoneyPotService:WaitForChild("RF", 10)
        if RF then
            for _, name in ipairs({ "Craft", "Claim", "Stop" }) do
                Honey.Remotes[name] = RF:WaitForChild(name, 5)
            end
        end
    end

    local ExpeditionService = RemoteServices:WaitForChild("ExpeditionService", 10)
    if ExpeditionService then
        local RF = ExpeditionService:WaitForChild("RF", 10)
        if RF then
            for _, name in ipairs({ "Send", "Collect", "Recall" }) do
                Extra.Expedition.Remotes[name] = RF:WaitForChild(name, 5)
            end
        end
    end

    local FusionService = RemoteServices:WaitForChild("FusionService", 10)
    if FusionService then
        local RF = FusionService:WaitForChild("RF", 10)
        if RF then
            for _, name in ipairs({ "Start", "Claim" }) do
                Extra.Fusion.Remotes[name] = RF:WaitForChild(name, 5)
            end
        end
    end

    local ShinyStarService = RemoteServices:WaitForChild("ShinyStarService", 10)
    if ShinyStarService then
        local RF = ShinyStarService:WaitForChild("RF", 10)
        if RF then Extra.Stars.Remote = RF:WaitForChild("Collect", 5) end
    end

    local LuckyDuckyService = RemoteServices:WaitForChild("LuckyDuckyService", 10)
    if LuckyDuckyService then
        local RE = LuckyDuckyService:WaitForChild("RE", 10)
        if RE then Extra.Ducky.Spawn = RE:WaitForChild("Spawn", 5) end
        local RF = LuckyDuckyService:WaitForChild("RF", 10)
        if RF then
            Extra.Ducky.Remote = RF:WaitForChild("Claim", 5)
            Extra.Ducky.Nudge = RF:WaitForChild("Nudge", 5)
        end
    end

    local IslandService = RemoteServices:WaitForChild("IslandService", 10)
    if IslandService then
        local RE = IslandService:WaitForChild("RE", 10)
        if RE then
            Extra.Islands.Remotes.Island = RE:WaitForChild("IslandUnlockRequested", 5)
            Extra.Islands.Remotes.Result = RE:WaitForChild("IslandUnlockResult", 5)
            Extra.Islands.Remotes.Encounter = RE:WaitForChild("IslandPortalEncountered", 5)
        end
    end
    local TimeRiftIslandService = RemoteServices:WaitForChild("TimeRiftIslandService", 10)
    if TimeRiftIslandService then
        local RE = TimeRiftIslandService:WaitForChild("RE", 10)
        if RE then
            Extra.Islands.Remotes.Rift = RE:WaitForChild("IslandUnlockRequested", 5)
            Extra.Islands.Remotes.RiftResult = RE:WaitForChild("IslandUnlockResult", 5)
            Extra.Islands.Remotes.RiftEncounter = RE:WaitForChild("IslandPortalEncountered", 5)
        end
    end
    local TimeRiftService = RemoteServices:WaitForChild("TimeRiftService", 10)
    if TimeRiftService then
        local RE = TimeRiftService:WaitForChild("RE", 10)
        if RE then
            Extra.Islands.Remotes.World = RE:WaitForChild("UnlockRequested", 5)
            Extra.Islands.Remotes.WorldResult = RE:WaitForChild("UnlockResult", 5)
        end
    end

    local SkillTreeService = RemoteServices:WaitForChild("SkillTreeService", 10)
    if SkillTreeService then
        local RF = SkillTreeService:WaitForChild("RF", 10)
        if RF then
            Skill.UnlockRemote = RF:WaitForChild("Unlock", 10)
        end
    end
end

-- ------------------------------------------------------------------------
-- Game Modules (Safe Require)
-- ------------------------------------------------------------------------
-- ゲームのモジュール (require したもの)。無ければ nil のまま
local Mod = {
    DataController = nil,
    RebirthConfig = nil,
    RebirthButtonConfig = nil,
    LaunchEggConfig = nil,
    HatchRenderer = nil,
    SecretHatchRenderer = nil,
    PetIndexRewardConfig = nil,
    PetVisualConfig = nil,
    OriginalPetCatalog = nil,
    LaunchPetConfig = nil,
    QuestConfig = nil,
    IslandLandings = nil,
    HatchRulesConfig = nil,
    LazyContent = nil,
    PetCardRenderer = nil,
    SkillTreeFormula = nil,
    TapChestConfig = nil,
    FishingConfig = nil,
    FishingSim = nil,
    BreakableConfig = nil,
    IslandBreakableConfig = nil,
    MachineConfig = nil,
    EnchantConfig = nil,
    HoneyPotConfig = nil,
    WorldConfig = nil,
    RiftIslandConfig = nil,
    IslandConfig = nil,
    ExpeditionMapConfig = nil,
    ExpeditionFormula = nil,
    FusionPools = nil,
    FusionOdds = nil,
    ShinyStarConfig = nil,
}

pcall(function() Mod.DataController = isolated(require, ReplicatedStorage.Controllers.Core.DataController) end)
pcall(function() Mod.SkillTreeFormula = isolated(require, ReplicatedStorage.Shared.Progression.SkillTreeFormula) end)
pcall(function() Mod.FishingConfig = isolated(require, ReplicatedStorage.Shared.Minigames.Fishing.FishingConfig) end)
pcall(function() Mod.FishingSim = isolated(require, ReplicatedStorage.Shared.Minigames.Fishing.FishingSim) end)
pcall(function() Mod.IslandBreakableConfig = isolated(require, ReplicatedStorage.Shared.Game.IslandBreakableConfig) end)
pcall(function() Mod.BreakableConfig = isolated(require, ReplicatedStorage.Shared.Game.BreakableConfig) end)
pcall(function() Mod.MachineConfig = isolated(require, ReplicatedStorage.Shared.Pets.MachineConfig) end)
pcall(function() Mod.EnchantConfig = isolated(require, ReplicatedStorage.Shared.Pets.EnchantConfig) end)
pcall(function() Mod.HoneyPotConfig = isolated(require, ReplicatedStorage.Shared.Items.HoneyPotConfig) end)
pcall(function() Mod.WorldConfig = isolated(require, ReplicatedStorage.Shared.Progression.WorldConfig) end)
pcall(function() Mod.RiftIslandConfig = isolated(require, ReplicatedStorage.Shared.Progression.RiftIslandConfig) end)
pcall(function() Mod.IslandConfig = isolated(require, ReplicatedStorage.Shared.Progression.IslandConfig) end)
pcall(function() Mod.ExpeditionMapConfig = isolated(require, ReplicatedStorage.Shared.Game.ExpeditionMapConfig) end)
pcall(function() Mod.ExpeditionFormula = isolated(require, ReplicatedStorage.Shared.Game.ExpeditionFormula) end)
pcall(function() Mod.FusionPools = isolated(require, ReplicatedStorage.Shared.Pets.FusionPools) end)
pcall(function() Mod.FusionOdds = isolated(require, ReplicatedStorage.Shared.Pets.FusionOdds) end)
pcall(function() Mod.ShinyStarConfig = isolated(require, ReplicatedStorage.Shared.Game.ShinyStarConfig) end)
pcall(function() Mod.TapChestConfig = isolated(require, ReplicatedStorage.Shared.Game.TapChestConfig) end)
pcall(function() Mod.RebirthConfig = isolated(require, ReplicatedStorage.Shared.Progression.RebirthConfig) end)
pcall(function() Mod.RebirthButtonConfig = isolated(require, ReplicatedStorage.Shared.Progression.RebirthButtonConfig) end)
pcall(function() Mod.LaunchEggConfig = isolated(require, ReplicatedStorage.Shared.Pets.LaunchEggConfig) end)
pcall(function() Mod.HatchRenderer = isolated(require, ReplicatedStorage.Modules.Client.Pets.HatchRenderer) end)
pcall(function() Mod.SecretHatchRenderer = isolated(require, ReplicatedStorage.Modules.Client.Pets.SecretHatchRenderer) end)
pcall(function() Mod.PetIndexRewardConfig = isolated(require, ReplicatedStorage.Shared.Pets.PetIndexRewardConfig) end)
pcall(function() Mod.PetVisualConfig = isolated(require, ReplicatedStorage.Shared.Pets.PetVisualConfig) end)
pcall(function() Mod.OriginalPetCatalog = isolated(require, ReplicatedStorage.Shared.Pets.OriginalPetCatalog) end)
pcall(function() Mod.LaunchPetConfig = isolated(require, ReplicatedStorage.Shared.Pets.LaunchPetConfig) end)
pcall(function() Mod.QuestConfig = isolated(require, ReplicatedStorage.Shared.Quests.QuestConfig) end)
pcall(function() Mod.IslandLandings = isolated(require, ReplicatedStorage.Shared.Progression.IslandLandings) end)
pcall(function() Mod.HatchRulesConfig = isolated(require, ReplicatedStorage.Shared.Pets.HatchRulesConfig) end)
pcall(function() Mod.LazyContent = isolated(require, ReplicatedStorage.Modules.Client.Core.LazyContent) end)
pcall(function() Dig.Config = isolated(require, ReplicatedStorage.Shared.Minigames.DigConfig) end)
pcall(function() Dig.World = isolated(require, ReplicatedStorage.Shared.Minigames.DigWorld) end)
pcall(function() Dig.RewardPopup = isolated(require, ReplicatedStorage.Controllers.Minigames.DigRewardPopup) end)

-- ------------------------------------------------------------------------
-- State Variables
-- ------------------------------------------------------------------------
local scriptRunning = true

-- Auto Tap / Auto Rebirth / 報酬の状態
local Farm = {
    TapEnabled = false,
    TapDelay = 0.01,
    TapSeq = 0,
    RebirthEnabled = false,
    RebirthMode = "Auto Max",
    RebirthSlot = 1,
    LastSlotCount = 0,
    IndexEnabled = false,
    IndexInterval = 5,
    QuestsEnabled = false,
    QuestInterval = 1.0,
}

-- Auto Hatch Tracker State & Analytics
local hatchTracker = {
    totalHatched = 0,
    sessionStartTime = nil,
    totalCoinsSpent = 0,
    lastEggName = "None",
    targetEgg = nil,          -- Auto Hatch が今狙っている卵
    lastHatchedPet = nil,
    bestPet = nil,
    recentBatches = {},
    species = {},             -- [ペット名] = { Name, Rarity, Rank, Count } (セッションのドロップ)
    eggStreak = {},           -- [卵名] = 一番レアな通常ペットが出てから開けた数
    secretAlertUntil = 0,
    rarityCounts = {
        Common = 0,
        Rare = 0,
        Epic = 0,
        Legendary = 0,
        Mythical = 0,
        Godly = 0,
        Secret = 0
    },
    stopOnSecret = true,
    notifyOnRare = true,
    alertMode = "Min Rarity",              -- "Min Rarity" or "Custom"
    alertMinRarity = "Legendary",          -- "Rare", "Epic", "Legendary", "Mythical", "Godly", "Secret"
    alertCustomRarities = {
        Legendary = true,
        Mythical = true,
        Godly = true,
        Secret = true,
    },
    alertSpecial = true,                   -- Shiny / Golden / Rainbow
}

-- Auto Golden の状態 (Toggle / Dropdown / Gallery は UI の部品)
local Golden = {
    Enabled = false,
    TargetMode = "All Pets",  -- "All Pets" or "Selected Pet"
    SelectedPet = nil,
    PerCraft = 6,  -- 1〜6 (6 = 100% 確定成功)
    LimitMode = "No Limit",  -- "No Limit" or "Custom Count"
    TargetCount = 5,  -- 目標作成数
    Crafted = 0,  -- 今回セッション作成数
    Delay = 0.25,  -- 待機秒数
    ProtectSecrets = true,  -- シークレットペットの誤消費防止
    KeepOne = false,  -- 各種ノーマルペットを最低1体残す
    LastSig = "",
    Toggle = nil,
    Dropdown = nil,
    Gallery = nil,
}

-- Auto Break / ClickerChest の状態
local Chest = {
    BreakEnabled = false,
    IslandHopper = true,  -- 常に探すモード (全島自動巡回)
    SpeedPreset = "Fast (200)",
    TweenSpeed = 200,  -- studs/s (スムーズ移動、高速デフォルト)
    MaxDistance = 600,  -- studs (通常探索範囲)
    TapDelay = 0.025,  -- 秒 (破壊タップ間隔、最高速最適化)
    BreakTimeout = 6.0,  -- 秒 (1つのチェストにかける最大滞在時間)
    OffsetHeight = 3.0,  -- studs (チェスト上空の滞空高さ)
    DelayBetween = 0.0,  -- 秒 (破壊後の次チェスト移行待機: 0秒で最速移行)
    HopDelay = 0.8,  -- 秒 (島巡回時の待機時間)
    StatusText = "Idle",
    StatusCode = "IDLE",  -- "IDLE", "TRACKING", "BREAKING", "HOPPING"
    CurrentTargetName = "Searching...",
    CurrentDist = 0,
    BrokenCount = 0,  -- セッション内累計破壊数
    HopIndex = 1,  -- 島巡回インデックス
    CurrentHp = 0,
    MaxHp = 0,
    TargetMode = "All",          -- "All" | "Chests Only" | "Mobs Only" | "Custom"
    Kinds = { Chest = true, Mob = true, Meteor = true, Event = true, Other = true },
    MobIslands = {},             -- [島] = false なら、その島の動く敵は壊さない
    Priority = "Nearest",        -- "Nearest" | "Mobs First" | "Chests First" | "Events First"
    SkipCooldownMobs = true,     -- 動く敵だけの時は、敵が出ている島だけ回る
    KindCounts = {},             -- 種類ごとの壊した数
}

-- ------------------------------------------------------------------------
-- Hatch Animation Skip Hook
-- ------------------------------------------------------------------------
local origHatchPlay = nil
local origSecretPlay = nil

if Mod.HatchRenderer and type(Mod.HatchRenderer.Play) == "function" then
    origHatchPlay = Mod.HatchRenderer.Play
    Mod.HatchRenderer.Play = function(self, p1, p2, callback, p4, ...)
        if Hatch.SkipAnim then
            if callback then
                task.spawn(callback)
            end
            return
        end
        return origHatchPlay(self, p1, p2, callback, p4, ...)
    end
end

if Mod.SecretHatchRenderer and type(Mod.SecretHatchRenderer.Play) == "function" then
    origSecretPlay = Mod.SecretHatchRenderer.Play
    Mod.SecretHatchRenderer.Play = function(self, pet, callback, ...)
        if Hatch.SkipAnim then
            if callback then
                task.spawn(callback)
            end
            return
        end
        return origSecretPlay(self, pet, callback, ...)
    end
end

-- ------------------------------------------------------------------------
-- Number Formatting Helper
-- ------------------------------------------------------------------------
-- (トラッカーが毎フレーム呼ぶので、ゲームの FormatNumber は使わず自前で整形する)
local function formatNumber(n)
    n = tonumber(n)
    if not n or n ~= n then return "0" end
    if n < 1000 then return tostring(math.floor(n)) end
    local suffixes = { "", "K", "M", "B", "T", "Qa", "Qi", "Sx", "Sp", "Oc", "No", "Dc" }
    local sIndex = 1
    local num = n
    while num >= 1000 and sIndex < #suffixes do
        num = num / 1000
        sIndex = sIndex + 1
    end
    -- 有効数字 3 桁 (1.25K / 12.5K / 125K)
    local fmt = num >= 100 and "%.0f" or (num >= 10 and "%.1f" or "%.2f")
    local s = string.format(fmt, num)
    s = string.gsub(s, "%.?0+$", function(z) return string.find(s, "%.") and "" or z end)
    return s .. suffixes[sIndex]
end

-- ------------------------------------------------------------------------
-- Character & Global Movement State
-- ------------------------------------------------------------------------
local currentTween = nil

local function getHRP()
    local char = LocalPlayer.Character
    if not char then return nil end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    if hrp and hrp:IsA("BasePart") then
        return hrp
    end
    return nil
end

-- キャラクター衝突判定の正常復元 (ピクピク振動・地面沈み込みの完全防止)
local function restoreCharacterCollisions()
    local char = LocalPlayer.Character
    if char then
        for _, p in ipairs(char:GetDescendants()) do
            if p:IsA("BasePart") and p.Name ~= "HumanoidRootPart" then
                p.CanCollide = true
            end
        end
    end
end

-- ------------------------------------------------------------------------
-- Data Helper
-- ------------------------------------------------------------------------
-- Replica は一度取れたら使い回す (ただのテーブルなので、中身の読み取りではゲームのコードは動かない)
local cachedReplica = nil
local function getPlayerData()
    if cachedReplica and type(rawget(cachedReplica, "Data")) == "table" then
        return cachedReplica.Data
    end
    if not Mod.DataController then
        pcall(function()
            local controllers = ReplicatedStorage:FindFirstChild("Controllers")
            local core = controllers and controllers:FindFirstChild("Core")
            if core and core:FindFirstChild("DataController") then
                Mod.DataController = isolated(require, core.DataController)
            end
        end)
    end
    if Mod.DataController and Mod.DataController.GetReplica then
        local replica = isolated(function() return Mod.DataController:GetReplica() end)
        if type(replica) == "table" and type(rawget(replica, "Data")) == "table" then
            cachedReplica = replica
            return replica.Data
        elseif replica and replica.Data then
            return replica.Data
        end
    end
    return nil
end

-- ------------------------------------------------------------------------
-- World 1 (Main) / World 2 (Time Rift)
--   通貨・リバース・リバースボタンは世界ごとに別のキー (WorldConfig)。
--   今いる世界は data.Progression.World ("Main" / "TimeRift")
-- ------------------------------------------------------------------------
local World = {
    Fallback = {
        Main = { Key = "Main", Name = "World 1", CoinsKey = "Coins", GemsKey = "Gems", RebirthsKey = "Rebirths",
            ButtonsKey = "RebirthButtons", CoinName = "Coins", GemName = "Gems", PriceScale = 1 },
        TimeRift = { Key = "TimeRift", Name = "Time Rift", CoinsKey = "RiftCoins", GemsKey = "RiftGems", RebirthsKey = "RiftRebirths",
            ButtonsKey = "RiftRebirthButtons", CoinName = "Rift Coins", GemName = "Rift Gems", PriceScale = 12500000 },
    },
}
World.Cfg = function(key)
    local wc = Mod.WorldConfig
    local cfg = wc and type(wc.Worlds) == "table" and wc.Worlds[key or "Main"]
    return cfg or World.Fallback[key or "Main"] or World.Fallback.Main
end
World.Key = function(data)
    data = data or getPlayerData()
    local k = data and type(data.Progression) == "table" and data.Progression.World
    if type(k) ~= "string" then return "Main" end
    local wc = Mod.WorldConfig
    if World.Fallback[k] or (wc and type(wc.Worlds) == "table" and wc.Worlds[k]) then return k end
    return "Main"
end
World.Read = function(t, k)
    local v = type(t) == "table" and tonumber(t[k]) or nil
    if v == nil or v ~= v then return 0 end
    return v
end
World.Coins = function(data, key)
    data = data or getPlayerData()
    return World.Read(data and data.Currencies, World.Cfg(key or World.Key(data)).CoinsKey)
end
World.Gems = function(data, key)
    data = data or getPlayerData()
    return World.Read(data and data.Currencies, World.Cfg(key or World.Key(data)).GemsKey)
end
World.Rebirths = function(data, key)
    data = data or getPlayerData()
    return World.Read(data and data.Statistics, World.Cfg(key or World.Key(data)).RebirthsKey)
end
World.Buttons = function(data, key)
    data = data or getPlayerData()
    return World.Read(data and data.Upgrades, World.Cfg(key or World.Key(data)).ButtonsKey)
end
World.Name = function(key)
    return tostring(World.Cfg(key or World.Key()).Name or "World 1")
end
World.IsUnlocked = function(key, data)
    if key == nil or key == "Main" then return true end
    data = data or getPlayerData()
    local w = data and type(data.Progression) == "table" and data.Progression.UnlockedWorlds
    return type(w) == "table" and w[key] == true
end
-- その島がどちらの世界か
World.IslandWorld = function(name)
    if name == "World 2 Spawn" or name == "Prehistoric Island" or name == "Ice Age" then return "TimeRift" end
    local rc = Mod.RiftIslandConfig
    if rc and type(rc.Islands) == "table" and rc.Islands[name] then return "TimeRift" end
    return "Main"
end
-- その場所がどちらの世界か (World 2 は workspace.World2 の大きな箱の中。RiftIslandConfig.AreaAt と同じ)
World.AreaOf = function(pos)
    local rc = Mod.RiftIslandConfig
    if rc and rc.AreaAt then
        local ok, area = pcall(rc.AreaAt, pos)
        if ok then return area ~= nil and "TimeRift" or "Main" end
    end
    local d = pos - Vector3.new(569, 2125, 7073)
    if math.abs(d.X) <= 5120 and math.abs(d.Y) <= 1875 and math.abs(d.Z) <= 5120 then return "TimeRift" end
    return "Main"
end
-- 世界は「Time Rift の入口を通った時」にサーバーが切り替える (瞬間移動では変わらない)。
-- 今いる世界と違う世界の場所へ行くと、タップの倍率やリバースがおかしくなるので、ガード中は行かない
World.Guard = true
World.Blocked = function(target) return World.Guard and target ~= nil and target ~= World.Key() end
World.BlockedAt = function(pos) return World.Guard and pos ~= nil and World.AreaOf(pos) ~= World.Key() end
World.BlockText = function(target)
    return string.format(L("%s にいる間は休止 (%s の場所。ポータルで %s へ行くと動きます)"), World.Name(World.Key()), World.Name(target), World.Name(target))
end

local function getCoins()
    local data = getPlayerData()
    if data and type(data.Currencies) == "table" then
        return World.Coins(data) -- 今いる世界のコイン (Time Rift なら Rift Coins)
    end
    local ls = LocalPlayer:FindFirstChild("leaderstats")
    if ls then
        for _, n in ipairs({"Coins", "💰 Coins", "Coin", "Money"}) do
            local item = ls:FindFirstChild(n)
            if item and item.Value then
                local c = tonumber(item.Value)
                if c then return c end
            end
        end
    end
    return 0
end

-- ------------------------------------------------------------------------
-- Rebirth Data Helpers
-- ------------------------------------------------------------------------
local fallbackRebirthAmounts = { 1, 5, 25, 125, 600, 3000, 15000, 75000, 400000, 2000000, 10000000, 50000000, 250000000, 1200000000, 6000000000, 30000000000, 150000000000, 750000000000, 4000000000000, 20000000000000 }

local function getUnlockedSlotCount()
    local data = getPlayerData()
    if not data then return 1 end
    local world = World.Key(data)
    local upgrades = World.Buttons(data, world)
    if Mod.RebirthButtonConfig and Mod.RebirthButtonConfig.GetOptionCount then
        local count = isolated(Mod.RebirthButtonConfig.GetOptionCount, upgrades, world)
        if type(count) == "number" then return count end
    end
    return math.clamp(1 + math.floor(upgrades), 1, 18)
end

local function getRebirthSlotInfo(index)
    local data = getPlayerData()
    local world = World.Key(data)
    local rebirths = data and World.Rebirths(data, world) or 0
    local amount = 1
    if Mod.RebirthConfig and Mod.RebirthConfig.GetAmountFromIndex then
        local amt = isolated(Mod.RebirthConfig.GetAmountFromIndex, index)
        if type(amt) == "number" then amount = amt end
    else
        if index <= #fallbackRebirthAmounts then
            amount = fallbackRebirthAmounts[index]
        else
            amount = fallbackRebirthAmounts[#fallbackRebirthAmounts] * 5 ^ (index - #fallbackRebirthAmounts)
        end
    end

    local price = 800
    if Mod.RebirthConfig and Mod.RebirthConfig.GetPrice then
        local pr = isolated(Mod.RebirthConfig.GetPrice, amount, rebirths, nil, world)
        if type(pr) == "number" then price = pr end
    else
        price = math.round(800 * amount / 10) * 10 * (rebirths * 0.21875 + 1) * (World.Cfg(world).PriceScale or 1)
    end
    return amount, price
end

local function getBestAffordableSlot()
    local data = getPlayerData()
    if not data then return nil, 1 end
    local coins = World.Coins(data)
    local optionCount = getUnlockedSlotCount()
    local bestSlot = nil
    for i = 1, optionCount do
        local _, price = getRebirthSlotInfo(i)
        if price <= coins then
            bestSlot = i
        end
    end
    return bestSlot, optionCount
end

-- ------------------------------------------------------------------------
-- Egg Data Helpers & Teleport Logic
-- ------------------------------------------------------------------------
local EggList = {
    { Name = "Basic", Price = 100, Zone = "Spawn" },
    { Name = "Spotted", Price = 2500, Zone = "Spawn" },
    { Name = "Spiked", Price = 200000, Zone = "Spawn" },
    { Name = "Forest", Price = 2000000, Zone = "Forest" },
    { Name = "Nimbus", Price = 5000000, Zone = "Spawn", Island = "Sky Island" },
    { Name = "Sky", Price = 25000000, Zone = "Spawn", Island = "Sky Island" },
    { Name = "Snowman", Price = 30000000, Zone = "Winter" },
    { Name = "Pumpkin", Price = 300000000, Zone = "Spawn", Island = "Autumn" },
    { Name = "30M Visits", Price = 300000000, Zone = "Spawn" },
    { Name = "Mushroom", Price = 60000000000, Zone = "Spawn", Island = "Mushroom" },
    { Name = "Mycelium", Price = 200000000000, Zone = "Spawn", Island = "Mushroom" },
    { Name = "Cactus", Price = 1000000000000, Zone = "Spawn", Island = "Desert" },
    { Name = "Geode", Price = 13000000000000, Zone = "Spawn", Island = "Crystal Cave" },
    { Name = "Crystal", Price = 25000000000000, Zone = "Spawn", Island = "Crystal Cave" },
    { Name = "Void", Price = 1900000000000000, Zone = "Spawn", Island = "Shadow Realm" },
    { Name = "Volcanic", Price = 2.5e16, Zone = "Spawn", Island = "Volcano" },
    { Name = "Draconic", Price = 7.5e16, Zone = "Spawn", Island = "Volcano" },
    { Name = "Heaven", Price = 2.25e17, Zone = "Spawn", Island = "Heaven" },
}

-- LaunchEggConfig から最新データを動的にマージ
pcall(function()
    if Mod.LaunchEggConfig and type(Mod.LaunchEggConfig) == "table" then
        local dynamicList = {}
        for eggName, cfg in pairs(Mod.LaunchEggConfig) do
            if type(cfg) == "table" and cfg.Price and cfg.Price > 0 then
                table.insert(dynamicList, {
                    Name = eggName,
                    Price = cfg.Price,
                    Zone = cfg.Zone or "Spawn",
                    Island = cfg.Island,
                    World = cfg.World or "Main", -- World 2 の卵は "TimeRift" (値段は Rift Coins)
                })
            end
        end
        if #dynamicList > 0 then
            table.sort(dynamicList, function(a, b) return a.Price < b.Price end)
            EggList = dynamicList
        end
    end
end)

-- ------------------------------------------------------------------------
-- Egg Coordinate Memory & Streaming Teleport Helpers
-- ------------------------------------------------------------------------
local cachedEggCFrames = {} -- [eggName] = CFrame (動的学習・永続キャッシュ)

-- 各アイランドの正規着地座標 (All_GameScripts_Dump.lua line 523752 / 510198 準拠)
-- ※ゲームの IslandLandings モジュールと別名にする (同名だとモジュールが上書きされ、島巡回でエラーになっていた)
local IslandLandingPositions = {
    ["Sky Island"]   = Vector3.new(1, -61.8, -1915.8),
    ["Autumn"]       = Vector3.new(-38.8, 871.3, -1727.8),
    ["Mushroom"]     = Vector3.new(-200.7, 1999.5, -1939.2),
    ["Desert"]       = Vector3.new(-180, 3615.9, -1819.3),
    ["Crystal Cave"] = Vector3.new(58.6, 5437.5, -2002.8),
    ["Shadow Realm"] = Vector3.new(150.4, 7667.5, -1985.5),
    ["Volcano"]      = Vector3.new(-149, 11060.1, -1997.7),
    ["Heaven"]       = Vector3.new(-174, 15333, -1970),
    -- World 2 (Time Rift)。同じサーバーの別の場所 (workspace.World2)
    ["World 2 Spawn"]      = Vector3.new(46, 600, 7031),
    ["Prehistoric Island"] = Vector3.new(957, 900.3, 7131.2),
    ["Ice Age"]            = Vector3.new(1533.8, 1348, 7116.5),
}
-- ゲームの RiftIslandConfig から最新の着地点を読む (島が増えても追従)
pcall(function()
    local rift = Mod.RiftIslandConfig
    for name, v in pairs(rift and type(rift.Islands) == "table" and rift.Islands or {}) do
        if type(v) == "table" and type(v.Landing) == "table" and typeof(v.Landing.Position) == "Vector3" then
            IslandLandingPositions[name] = v.Landing.Position
        end
    end
end)

-- 各卵の所属ワールド/アイランドに基づく事前基準座標 (未レンダリング時の先行TP用)
local eggFallbackPositions = {
    -- スポーン・地上エリア (Y ≒ -519)
    ["Basic"]        = Vector3.new(-51, -519, -1925),
    ["Spotted"]      = Vector3.new(-51, -519, -1925),
    ["Spiked"]       = Vector3.new(-51, -519, -1925),
    ["Forest"]       = Vector3.new(-51, -519, -1925),
    ["Snowman"]      = Vector3.new(-51, -519, -1925),
    ["30M Visits"]   = Vector3.new(-51, -519, -1925),
    -- 各種浮遊島 (Sky Island 〜 Heaven)
    ["Nimbus"]       = Vector3.new(1, -61.8, -1915.8),
    ["Sky"]          = Vector3.new(1, -61.8, -1915.8),
    ["Pumpkin"]      = Vector3.new(-38.8, 871.3, -1727.8),
    ["Mushroom"]     = Vector3.new(-200.7, 1999.5, -1939.2),
    ["Mycelium"]     = Vector3.new(-200.7, 1999.5, -1939.2),
    ["Cactus"]       = Vector3.new(-180, 3615.9, -1819.3),
    ["Geode"]        = Vector3.new(58.6, 5437.5, -2002.8),
    ["Crystal"]      = Vector3.new(58.6, 5437.5, -2002.8),
    ["Void"]         = Vector3.new(150.4, 7667.5, -1985.5),
    ["Volcanic"]     = Vector3.new(-149, 11060.1, -1997.7),
    ["Draconic"]     = Vector3.new(-149, 11060.1, -1997.7),
    ["Heaven"]       = Vector3.new(-174, 15333, -1970),
}

local function isEggUnlocked(eggInfo)
    local eggName = type(eggInfo) == "table" and eggInfo.Name or eggInfo
    if not eggName then return false end
    if eggName == "Basic" then return true end

    local cfg = nil
    if type(eggInfo) == "table" then
        cfg = eggInfo
    else
        for _, e in ipairs(EggList) do
            if e.Name == eggName then
                cfg = e
                break
            end
        end
    end

    local data = getPlayerData()

    -- World 2 (Time Rift) の卵は、その世界が解放されていないと使えない
    if cfg and cfg.World and cfg.World ~= "Main" and not World.IsUnlocked(cfg.World, data) then
        return false
    end

    -- 1. ゲーム公式データ Data.Eggs.Unlocked チェック (最優先・確実)
    if data and data.Eggs and data.Eggs.Unlocked then
        if data.Eggs.Unlocked[eggName] == true then
            return true
        end
    end

    -- 2. 実世界 (Workspace.Eggs) のロック状態チェック (EggLock / Lock が無ければ解放済み)
    local eggsFolder = workspace:FindFirstChild("Eggs")
    if eggsFolder then
        local eggModel = eggsFolder:FindFirstChild(eggName)
        if eggModel then
            local lock = eggModel:FindFirstChild("EggLock") or eggModel:FindFirstChild("EggLockShells") or eggModel:FindFirstChild("Lock")
            if not lock then
                return true
            end
        end
    end

    -- 3. 初期スポーンゾーン卵 (Spotted, Spiked)
    if eggName == "Spotted" or eggName == "Spiked" then
        return true
    end

    -- 4. 島進行度チェック (Progression.UnlockedIslands)
    if data and data.Progression and data.Progression.UnlockedIslands and cfg and cfg.Island then
        if data.Progression.UnlockedIslands[cfg.Island] == true then
            return true
        end
    end

    -- 5. スポーン界の一般卵 (Island指定なしの卵で、ロックがなければ解放とみなす)
    if cfg and not cfg.Island and (cfg.Zone == "Spawn" or cfg.Zone == "Forest" or cfg.Zone == "Winter") then
        return true
    end

    return false
end

-- 今いる世界の一番安い卵 (見つからなければ Basic)
local function firstEggHere()
    local here = World.Key()
    for _, egg in ipairs(EggList) do
        if (egg.World or "Main") == here then return egg end
    end
    return EggList[1]
end

local function getUnlockedEggs()
    local list = {}
    local here = World.Key()
    for _, egg in ipairs(EggList) do
        -- 今いる世界の卵だけ (別の世界の卵は、その世界にいないと開けられない)
        if (egg.World or "Main") == here and isEggUnlocked(egg) then
            table.insert(list, egg)
        end
    end
    if #list == 0 then
        table.insert(list, firstEggHere())
    end
    return list
end

local function getBestAffordableEgg(count)
    local coins = getCoins()
    local multiplier = count or 1
    local best = nil
    local here = World.Key()
    for _, egg in ipairs(EggList) do
        if (egg.World or "Main") == here and isEggUnlocked(egg) then
            if coins >= (egg.Price * multiplier) then
                best = egg
            end
        end
    end
    -- 所持金が足りない場合でも、解放済みの最も安い卵をフォールバックとして返す (絶対 nil にしない)
    if not best then
        for _, egg in ipairs(EggList) do
            if (egg.World or "Main") == here and isEggUnlocked(egg) then
                best = egg
                break
            end
        end
    end
    return best or firstEggHere()
end

-- 卵モデルの正確な CFrame 取得
local function getEggCFrame(eggModel)
    if not eggModel then return nil end
    local egg = eggModel:FindFirstChild("Egg")
    if egg then
        if egg:IsA("BasePart") then return egg.CFrame end
        if egg:IsA("Model") then
            if egg.PrimaryPart then return egg.PrimaryPart.CFrame end
            local bp = egg:FindFirstChildWhichIsA("BasePart", true)
            if bp then return bp.CFrame end
        end
    end
    if eggModel.PrimaryPart then return eggModel.PrimaryPart.CFrame end
    local bp = eggModel:FindFirstChildWhichIsA("BasePart", true)
    if bp then return bp.CFrame end
    local s, cf = pcall(function() return eggModel:GetPivot() end)
    if s and cf and cf ~= CFrame.identity and cf.Position ~= Vector3.zero then
        return cf
    end
    return nil
end

-- 卵モデルを動的に学習して座標キャッシュへ記憶
local function learnEggModel(child)
    if child and child:IsA("Model") then
        local cf = getEggCFrame(child)
        if cf then
            cachedEggCFrames[child.Name] = cf
        end
    end
end

-- 起動時の卵フォルダ監視・事前自動学習
task.spawn(function()
    pcall(function()
        local eggsFolder = workspace:FindFirstChild("Eggs") or workspace:WaitForChild("Eggs", 3)
        if eggsFolder then
            for _, c in ipairs(eggsFolder:GetChildren()) do
                learnEggModel(c)
            end
            track(eggsFolder.ChildAdded:Connect(function(c)
                task.defer(function()
                    learnEggModel(c)
                end)
            end))
        end
    end)
end)

-- 卵モデルの取得 (フォールバック待機付き)
local function getEggModel(eggName)
    if not eggName then return nil end
    local eggsFolder = workspace:FindFirstChild("Eggs")
    if not eggsFolder then
        pcall(function() eggsFolder = workspace:WaitForChild("Eggs", 1) end)
    end
    if not eggsFolder then return nil end

    local model = eggsFolder:FindFirstChild(eggName)
    if not model then
        -- 大小文字・部分一致フォールバック
        local lowerTarget = eggName:lower()
        for _, child in ipairs(eggsFolder:GetChildren()) do
            if child.Name:lower() == lowerTarget then
                return child
            end
        end
    end
    return model
end

-- 卵の目の前へ安全＆確実にテレポート
-- (Roblox StreamingEnabled 対応: 未レンダリング時は学習済み座標 or 島の正規着地座標へ RequestStreamAroundAsync を呼びつつ先行TPし、出現後に正面へ密着スナップ)
-- ※ピクピク揺れ・地面沈み込み・連続テレポートを完全に排除し、滑らかかつ安定した物理挙動を維持
local function teleportToEgg(eggName)
    if not eggName then return false end
    local hrp = getHRP()
    if not hrp then return false end
    local char = LocalPlayer.Character

    -- 1. まず現在レンダリングされている実モデルを探す
    local eggModel = getEggModel(eggName)
    local eggCF = eggModel and getEggCFrame(eggModel)

    if eggCF then
        -- 座標を記憶 (最新位置を学習)
        cachedEggCFrames[eggName] = eggCF

        -- 既に卵の有効ハッチ範囲内（10 studs以内）にいる場合は、一切テレポートもCFrame変更も行わない (ピクつき完全ゼロ)
        local distToEgg = (hrp.Position - eggCF.Position).Magnitude
        if distToEgg <= 10 then
            restoreCharacterCollisions()
            return true
        end
    else
        -- 2. 未レンダリング (StreamingEnabled で遠方にアンロードされている) 場合
        local rememberedCF = cachedEggCFrames[eggName]
        local targetPos = nil

        if rememberedCF then
            targetPos = rememberedCF.Position
        else
            targetPos = eggFallbackPositions[eggName]
            if not targetPos then
                for _, e in ipairs(EggList) do
                    if e.Name == eggName then
                        if e.Island then
                            targetPos = IslandLandingPositions[e.Island]
                        elseif e.World == "TimeRift" then
                            targetPos = IslandLandingPositions["World 2 Spawn"]
                        end
                        break
                    end
                end
            end
            if not targetPos then
                targetPos = Vector3.new(-51, -519, -1925) -- デフォルト Spawn
            end
        end

        -- 既に目標位置の至近距離にいるか判定 (15 studs 以内)
        local distToTarget = (hrp.Position - targetPos).Magnitude
        if distToTarget > 15 then
            -- Tween が動いていたら即キャンセル
            if currentTween then
                pcall(function() currentTween:Cancel() end)
                currentTween = nil
            end

            -- Roblox 公式ストリーミングロード要請 (All_GameScripts_Dump.lua line 165423 準拠)
            pcall(function()
                LocalPlayer:RequestStreamAroundAsync(targetPos, 5)
            end)

            -- まず記憶座標(または島着地座標)へテレポート (PivotTo で全体を一括スムーズ移動)
            local initialCF = rememberedCF or CFrame.new(targetPos + Vector3.new(0, 3, 0))
            if char then
                char:PivotTo(initialCF)
            else
                hrp.CFrame = initialCF
            end
            hrp.AssemblyLinearVelocity = Vector3.zero
            hrp.AssemblyAngularVelocity = Vector3.zero
            restoreCharacterCollisions()

            -- ストリーミングインを待機 (最大 1.0 秒、0.05秒間隔)
            local waited = 0
            while waited < 1.0 do
                eggModel = getEggModel(eggName)
                if eggModel then
                    eggCF = getEggCFrame(eggModel)
                    if eggCF then
                        cachedEggCFrames[eggName] = eggCF
                        break
                    end
                end
                task.wait(0.05)
                waited = waited + 0.05
            end
        else
            -- 既に目標位置付近にいる場合、実モデル出現を検知
            eggModel = getEggModel(eggName)
            if eggModel then
                eggCF = getEggCFrame(eggModel)
                if eggCF then
                    cachedEggCFrames[eggName] = eggCF
                end
            end
        end
    end

    -- 3. 卵の正確な正面へ密着スナップ (PivotTo による一発移動 ＆ 衝突安定化)
    local finalCF = eggCF or cachedEggCFrames[eggName]
    if finalCF then
        local eggPos = finalCF.Position
        local lookDir = finalCF.LookVector
        if lookDir.Magnitude < 0.1 then lookDir = Vector3.new(0, 0, 1) end

        local distToEgg = (hrp.Position - eggPos).Magnitude

        -- 既に卵の至近距離（10 studs以内）にいるなら移動しない
        if distToEgg <= 10 then
            restoreCharacterCollisions()
            return true
        end

        if currentTween then
            pcall(function() currentTween:Cancel() end)
            currentTween = nil
        end
        restoreCharacterCollisions()

        -- 卵の正面 4.5 studs 手前
        local standPos = eggPos + (lookDir * 4.5)
        local targetCF = CFrame.new(standPos, eggPos)

        if char then
            char:PivotTo(targetCF)
        else
            hrp.CFrame = targetCF
        end
        hrp.AssemblyLinearVelocity = Vector3.zero
        hrp.AssemblyAngularVelocity = Vector3.zero
        restoreCharacterCollisions()
        return true
    end

    restoreCharacterCollisions()
    return true
end

-- ------------------------------------------------------------------------
-- Auto Hatch Tracker & Analytics Helpers
-- ------------------------------------------------------------------------
-- レア度の並び (内訳バーの順番) と色 (Aozora / iOS のシステムカラー)
local RARITY_ORDER = { "Common", "Rare", "Epic", "Legendary", "Mythical", "Godly", "Secret" }

local RARITY_COLORS = {
    Common = Color3.fromRGB(174, 174, 178),
    Rare = Color3.fromRGB(10, 132, 255),
    Epic = Color3.fromRGB(191, 90, 242),
    Legendary = Color3.fromRGB(255, 159, 10),
    Mythical = Color3.fromRGB(255, 69, 58),
    Godly = Color3.fromRGB(255, 214, 10),
    Secret = Color3.fromRGB(255, 55, 95),
}

local rarityRank = {
    Basic = 1,
    Common = 2,
    Rare = 3,
    Epic = 4,
    Legendary = 5,
    Mythical = 6,
    Godly = 7,
    Secret = 8
}

-- "Secret I" / "Secret II" / "Secret X" のように段階があるので、段階が上ほど高くする
local secretTierValue = { I = 1, II = 2, III = 3, IV = 4, V = 5, X = 10 }

local function getRarityBucket(rarity)
    rarity = tostring(rarity or "")
    for i = #RARITY_ORDER, 1, -1 do
        if string.find(rarity, RARITY_ORDER[i], 1, true) then
            return RARITY_ORDER[i]
        end
    end
    return "Common"
end

local function getPetRarityRank(rarity)
    rarity = tostring(rarity or "")
    local bucket = getRarityBucket(rarity)
    local rank = rarityRank[bucket] or 1
    if bucket == "Secret" then
        local tier = string.match(rarity, "Secret%s+(%u+)")
        rank = rank + (secretTierValue[tier] or 0) * 0.1
    end
    return rank
end

local function getPetRarity(pet)
    if type(pet) ~= "table" then return "Common" end
    if type(pet.Rarity) == "string" and pet.Rarity ~= "" then
        return pet.Rarity
    end
    local cfg = Mod.LaunchPetConfig and pet.Name and Mod.LaunchPetConfig[pet.Name]
    if type(cfg) == "table" and type(cfg.Rarity) == "string" then
        return cfg.Rarity
    end
    return "Common"
end

local function resetHatchTracker()
    hatchTracker.totalHatched = 0
    hatchTracker.sessionStartTime = nil
    hatchTracker.totalCoinsSpent = 0
    hatchTracker.lastEggName = "None"
    hatchTracker.lastHatchedPet = nil
    hatchTracker.bestPet = nil
    hatchTracker.recentBatches = {}
    hatchTracker.species = {}
    hatchTracker.eggStreak = {}
    hatchTracker.secretAlertUntil = 0
    for k in pairs(hatchTracker.rarityCounts) do
        hatchTracker.rarityCounts[k] = 0
    end
    if HatchHUD then
        pcall(function() HatchHUD:Reset() end)
    end
end

-- 直近 12 秒の孵化数から速度を出す
local function getHatchSpeed()
    local now = os.clock()
    local windowSeconds = 12
    local totalEggs = 0
    local validBatches = {}

    for _, b in ipairs(hatchTracker.recentBatches) do
        if now - b.time <= windowSeconds then
            table.insert(validBatches, b)
            totalEggs = totalEggs + b.count
        end
    end
    hatchTracker.recentBatches = validBatches

    if #validBatches < 2 then
        return 0, 0
    end

    local dt = now - validBatches[1].time
    if dt < 0.5 then dt = 0.5 end

    local eps = totalEggs / dt
    return eps, eps * 60
end

-- 卵ごとの「狙い目」: 一番レアな通常ペット (Chase) と、一番出やすいシークレット (Secret)
-- 設定は変わらないので卵ごとに 1 回だけ計算する
local eggForecastCache = {}

local function getEggForecast(eggName)
    if type(eggName) ~= "string" or eggName == "" or eggName == "None" then
        return nil
    end
    local cached = eggForecastCache[eggName]
    if cached ~= nil then
        return cached or nil
    end

    local cfg = Mod.LaunchEggConfig and Mod.LaunchEggConfig[eggName]
    if type(cfg) ~= "table" then
        eggForecastCache[eggName] = false
        return nil
    end

    local chase, secret = nil, nil
    if type(cfg.Pets) == "table" then
        for name, chance in pairs(cfg.Pets) do
            if type(chance) == "number" and chance > 0 and (not chase or chance < chase.Chance) then
                chase = { Name = name, Chance = chance }
            end
        end
    end
    if type(cfg.Secrets) == "table" then
        for name, oneIn in pairs(cfg.Secrets) do
            if type(oneIn) == "number" and oneIn > 0 then
                local pct = 100 / oneIn
                if not secret or pct > secret.Chance then
                    secret = { Name = name, Chance = pct }
                end
            end
        end
    end

    for _, entry in ipairs({ chase or false, secret or false }) do
        if entry then
            entry.Expected = math.max(1, math.floor(100 / entry.Chance + 0.5))
            entry.Rarity = getPetRarity({ Name = entry.Name })
        end
    end
    -- 1 種類しかいない卵などは Chase にしない
    if chase and chase.Chance >= 50 then
        chase = nil
    end

    local result = (chase or secret) and { Chase = chase, Secret = secret } or false
    eggForecastCache[eggName] = result
    return result or nil
end

-- シークレットの天井 (0〜1)。データが無ければ nil
local function getSecretPity(eggName)
    local data = getPlayerData()
    local pity = data and data.Eggs and data.Eggs.Pity and data.Eggs.Pity[eggName]
    pity = tonumber(pity)
    if not pity then return nil end
    local maxSec = (Mod.HatchRulesConfig and tonumber(Mod.HatchRulesConfig.SecretPitySeconds)) or 172800
    return math.clamp(pity / math.max(maxSec, 1), 0, 1)
end

local function recordHatchEvent(eggName, petsList, count)
    local now = os.clock()
    count = tonumber(count) or (type(petsList) == "table" and #petsList) or 1
    if count <= 0 then return end

    if not hatchTracker.sessionStartTime then
        hatchTracker.sessionStartTime = now
    end
    if type(eggName) == "string" and eggName ~= "" and eggName ~= "None" then
        hatchTracker.lastEggName = eggName
    else
        eggName = hatchTracker.lastEggName
    end

    hatchTracker.totalHatched = hatchTracker.totalHatched + count
    table.insert(hatchTracker.recentBatches, { time = now, count = count })
    -- トラッカーを隠している間も溜まり続けないように (速度は直近 12 秒しか使わない)
    if #hatchTracker.recentBatches > 256 then
        table.remove(hatchTracker.recentBatches, 1)
    end

    local eggCfg = Mod.LaunchEggConfig and Mod.LaunchEggConfig[eggName]
    if type(eggCfg) == "table" and tonumber(eggCfg.Price) then
        hatchTracker.totalCoinsSpent = hatchTracker.totalCoinsSpent + eggCfg.Price * count
    end

    local forecast = getEggForecast(eggName)
    hatchTracker.eggStreak[eggName] = (hatchTracker.eggStreak[eggName] or 0) + count

    local batch = {}
    local secretPet, rarePet = nil, nil

    local function isPetAlertable(petRec)
        if not petRec then return false end
        local isSpecial = (petRec.Tier and petRec.Tier ~= "Normal") or (petRec.Mutation and petRec.Mutation ~= "Normal")
        if hatchTracker.alertSpecial and isSpecial then
            return true
        end
        local b = getRarityBucket(petRec.Rarity)
        if hatchTracker.alertMode == "Custom" then
            local map = hatchTracker.alertCustomRarities
            return map and map[b] == true
        else
            local minRank = rarityRank[hatchTracker.alertMinRarity] or rarityRank.Legendary
            return (petRec.Rank or 0) >= minRank
        end
    end

    if type(petsList) == "table" then
        for _, p in ipairs(petsList) do
            if type(p) == "table" then
                local name = tostring(p.Name or "Unknown")
                local rarity = getPetRarity(p)
                local rec = {
                    Name = name,
                    Rarity = rarity,
                    Rank = getPetRarityRank(rarity),
                    Tier = p.Tier or "Normal",
                    Mutation = p.Mutation or "Normal",
                    Egg = eggName,
                    Time = now,
                }
                table.insert(batch, rec)

                local bucket = getRarityBucket(rarity)
                hatchTracker.rarityCounts[bucket] = (hatchTracker.rarityCounts[bucket] or 0) + 1

                local sp = hatchTracker.species[name]
                if not sp then
                    sp = { Name = name, Rarity = rarity, Rank = rec.Rank, Count = 0 }
                    hatchTracker.species[name] = sp
                end
                sp.Count = sp.Count + 1

                hatchTracker.lastHatchedPet = rec
                if not hatchTracker.bestPet or rec.Rank > hatchTracker.bestPet.Rank then
                    hatchTracker.bestPet = rec
                end

                if forecast and forecast.Chase and name == forecast.Chase.Name then
                    hatchTracker.eggStreak[eggName] = 0
                end

                if bucket == "Secret" then
                    secretPet = secretPet or rec
                elseif isPetAlertable(rec) and (not rarePet or rec.Rank > rarePet.Rank) then
                    rarePet = rec
                end
            end
        end
    end

    -- 通知は 1 回のハッチにつき 1 つだけ (8 連でも通知が積み重ならないように)
    if secretPet then
        hatchTracker.secretAlertUntil = now + 20
        if hatchTracker.stopOnSecret then
            Hatch.Enabled = false
            if Hatch.Toggle and Hatch.Toggle.Set then
                onUi(function() Hatch.Toggle:Set(false) end)
            end
        end
        if hatchTracker.notifyOnRare and isPetAlertable(secretPet) then
            local extra = {}
            if secretPet.Tier and secretPet.Tier ~= "Normal" then table.insert(extra, secretPet.Tier) end
            if secretPet.Mutation and secretPet.Mutation ~= "Normal" then table.insert(extra, secretPet.Mutation) end
            local extraStr = #extra > 0 and (" [" .. table.concat(extra, " ") .. "]") or ""
            notify({
                Title = "Secret pet hatched!",
                Content = string.format("%s (%s)%s%s", secretPet.Name, secretPet.Rarity, extraStr,
                    hatchTracker.stopOnSecret and " - Auto Hatch stopped" or ""),
                Type = "Success",
                Duration = 8
            })
        elseif hatchTracker.stopOnSecret then
            notify({
                Title = "Auto Hatch Stopped",
                Content = string.format("Secret pet hatched: %s (%s)", secretPet.Name, secretPet.Rarity),
                Type = "Warning",
                Duration = 6
            })
        end
    elseif rarePet and hatchTracker.notifyOnRare then
        local bucket = getRarityBucket(rarePet.Rarity)
        local notifType = "Info"
        local duration = 3.5
        if bucket == "Godly" then
            notifType = "Success"
            duration = 6
        elseif bucket == "Mythical" then
            notifType = "Success"
            duration = 5
        elseif bucket == "Legendary" then
            duration = 4
        end

        local extra = {}
        if rarePet.Tier and rarePet.Tier ~= "Normal" then table.insert(extra, rarePet.Tier) end
        if rarePet.Mutation and rarePet.Mutation ~= "Normal" then table.insert(extra, rarePet.Mutation) end
        local extraStr = #extra > 0 and (" [" .. table.concat(extra, " ") .. "]") or ""

        local title = string.format("%s pet hatched!", bucket)
        if #extra > 0 and (rarePet.Rank or 0) < rarityRank.Legendary then
            title = string.format("Special %s pet hatched!", table.concat(extra, "/"))
        end

        notify({
            Title = title,
            Content = string.format("%s (%s)%s", rarePet.Name, rarePet.Rarity, extraStr),
            Type = notifType,
            Duration = duration
        })
    end

    if HatchHUD then
        local ok, err = pcall(function() HatchHUD:Push(eggName, batch) end)
        if not ok then warn("[Larphub] tracker: " .. tostring(err)) end
    end
    if Webhook then
        local stopped = secretPet ~= nil and hatchTracker.stopOnSecret
        local ok, err = pcall(function() Webhook:OnHatch(eggName, batch, stopped) end)
        if not ok then warn("[Larphub] webhook: " .. tostring(err)) end
    end
end

-- ------------------------------------------------------------------------
-- Pet Visual & Inventory Helpers (Auto Golden - 高機能・壊れたロゴ排除)
-- ------------------------------------------------------------------------
local petImageCache = {}

local UNIT_CAMERA = (Vector3.new(-0.6, 0.5, -1)).Unit

pcall(function()
    local modules = ReplicatedStorage:FindFirstChild("Modules")
    local client = modules and modules:FindFirstChild("Client")
    local pets = client and client:FindFirstChild("Pets")
    if pets and pets:FindFirstChild("PetCardRenderer") then
        Mod.PetCardRenderer = isolated(require, pets.PetCardRenderer)
    end
end)

-- ペットモデルのテンプレート探索 (Content.Pets -> ColosseumAssets)
local function getPetModelTemplate(petName)
    if not petName or petName == "" or petName == "None" then return nil end

    if Mod.LazyContent and Mod.LazyContent.Touch then
        isolated(Mod.LazyContent.Touch, "Pets", petName)
    end

    local content = ReplicatedStorage:FindFirstChild("Content")
    local petsFolder = content and content:FindFirstChild("Pets")
    if petsFolder then
        local found = petsFolder:FindFirstChild(petName) or petsFolder:FindFirstChild(petName, true)
        if found and found:IsA("Model") then
            return found
        end
    end

    local colosseum = content and content:FindFirstChild("ColosseumAssets")
    local colosseumPets = colosseum and colosseum:FindFirstChild("Pets")
    if colosseumPets then
        local found = colosseumPets:FindFirstChild(petName) or colosseumPets:FindFirstChild(petName, true)
        if found and found:IsA("Model") then
            return found
        end
    end

    return nil
end

local function is3DPet(petName)
    if not petName or petName == "" or petName == "None" then return false end

    -- 1. PetVisualConfig による判定 (ゲーム本編で Model == true のものは 3D ViewportFrame レンダリング)
    if Mod.PetVisualConfig and Mod.PetVisualConfig[petName] then
        local cfg = Mod.PetVisualConfig[petName]
        if cfg.Model == true then
            return true
        end
        if cfg.Icon == true and type(cfg.Image) == "string" and cfg.Image ~= "" then
            return false
        end
    end

    -- 2. 30M イベントペットなどの判定
    if string.find(petName, "30M") then
        return true
    end

    -- 3. モデルが存在し、事前レンダリング 2D アイコンがない場合
    local template = getPetModelTemplate(petName)
    if template then
        if not Mod.PetVisualConfig or not Mod.PetVisualConfig[petName] or not Mod.PetVisualConfig[petName].Icon then
            return true
        end
    end

    return false
end

local function clonePetModelForIcon(template)
    if not template or not template:IsA("Model") then return nil end
    local clone = template:Clone()
    for _, desc in ipairs(clone:GetDescendants()) do
        if desc:IsA("BasePart") then
            desc.Anchored = true
            desc.CanCollide = false
            desc.CastShadow = false
        elseif desc:IsA("LuaSourceContainer") or desc:IsA("BillboardGui") or desc:IsA("Sound") or desc:IsA("ParticleEmitter") or desc:IsA("Highlight") then
            desc:Destroy()
        end
    end
    if clone.PrimaryPart == nil then
        local p = clone:FindFirstChild("PetFace", true) or clone:FindFirstChild("Head", true) or clone:FindFirstChildWhichIsA("BasePart", true)
        clone.PrimaryPart = p
    end
    if clone.PrimaryPart then
        clone.PrimaryPart.PivotOffset = CFrame.new(clone.PrimaryPart.PivotOffset.Position)
    end
    clone:PivotTo(CFrame.identity)
    return clone
end

local function calculatePetCameraCFrame(model)
    local center = nil
    for _, partName in ipairs({"Body", "Head", "PetFace"}) do
        local p = model:FindFirstChild(partName, true)
        if p then
            if p:IsA("BasePart") then
                center = p.Position
                break
            elseif p:IsA("Model") then
                center = p:GetBoundingBox().Position
                break
            end
        end
    end
    if not center then
        if model.PrimaryPart then
            center = model.PrimaryPart.Position
        else
            center = model:GetPivot().Position
        end
    end

    local _, size = model:GetBoundingBox()
    local dist = (math.max(size.Magnitude * 0.5, 0.5) / 0.2679491924311227) * 0.88
    local eyePos = center + UNIT_CAMERA * dist
    return CFrame.lookAt(eyePos, center)
end

-- ペットのモデルが読み込み済みか (ゲームのコードを呼ばずに、Content の中を見るだけ)
local function petModelLoaded(petName)
    local content = ReplicatedStorage:FindFirstChild("Content")
    local petsFolder = content and content:FindFirstChild("Pets")
    return petsFolder ~= nil and petsFolder:FindFirstChild(petName, true) ~= nil
end

-- opts: { Animated = bool (ゆっくり回す), Tier = "Normal" | "Golden" | ... }
-- ※ゲームのコード (PetIconViewport.Attach / LazyContent.WhenReady など) にスクリプトの UI を触らせない。
--   gethui の中の UI はゲーム側の権限では触れず、エラーの後にスレッドの権限が下がったままになり
--   「lacking capability Plugin」で UI が作れなくなるため。モデルだけ借りて、表示は自前のビューポートで行う
local function mount3DPetIcon(pvFrame, petName, opts)
    if not pvFrame or not pvFrame.Parent or not petName or petName == "" or petName == "None" then return end
    opts = opts or {}

    local existing = pvFrame:FindFirstChild("ModelIcon")
    if existing then
        if existing:GetAttribute("PetName") == petName then
            return
        end
        existing:Destroy()
    end

    pvFrame.ClipsDescendants = true

    -- Pre-touch with LazyContent to request model if not loaded
    if Mod.LazyContent and Mod.LazyContent.Touch then
        isolated(Mod.LazyContent.Touch, "Pets", petName)
    end

    local function hideNonViewports()
        for _, child in ipairs(pvFrame:GetChildren()) do
            if not child:IsA("ViewportFrame") and (child:IsA("Frame") or child:IsA("ImageLabel") or child:IsA("TextLabel")) then
                child.Visible = false
            end
        end
    end

    -- Priority 2: PetCardRenderer.CloneModel or getPetModelTemplate
    local template = nil
    if Mod.PetCardRenderer and Mod.PetCardRenderer.CloneModel then
        template = isolated(Mod.PetCardRenderer.CloneModel, petName, opts.Tier or "Normal")
        if typeof(template) ~= "Instance" or not template:IsA("Model") then
            template = nil
        end
    end
    if not template then
        local rawTpl = getPetModelTemplate(petName)
        if rawTpl then
            template = clonePetModelForIcon(rawTpl)
        end
    end

    if template then
        local vp = Instance.new("ViewportFrame")
        vp.Name = "ModelIcon"
        vp:SetAttribute("PetName", petName)
        vp.Size = UDim2.fromScale(1, 1)
        vp.Position = UDim2.fromScale(0, 0)
        vp.BackgroundTransparency = 1
        vp.ZIndex = 5
        vp.Ambient = Color3.fromRGB(185, 185, 185)
        vp.LightColor = Color3.fromRGB(255, 255, 255)
        vp.LightDirection = -UNIT_CAMERA + Vector3.new(0, -0.6, 0)

        local cam = Instance.new("Camera")
        cam.FieldOfView = 30
        local baseCF = calculatePetCameraCFrame(template)
        cam.CFrame = baseCF
        cam.Parent = vp
        vp.CurrentCamera = cam

        template.Parent = vp
        vp.Parent = pvFrame
        hideNonViewports()

        -- Animated: カメラをペットの周りでゆっくり往復させ、少し上下に揺らす
        if opts.Animated then
            local _, size = template:GetBoundingBox()
            local dist = (math.max(size.Magnitude * 0.5, 0.5) / 0.2679491924311227) * 0.88
            local center = baseCF.Position + baseCF.LookVector * dist
            local offset = baseCF.Position - center
            local t0 = os.clock()
            local conn
            conn = RunService.RenderStepped:Connect(function()
                if not vp.Parent or not scriptRunning then
                    conn:Disconnect()
                    return
                end
                if not vp.Visible or not pvFrame.Visible then return end
                local t = os.clock() - t0
                local rot = CFrame.Angles(0, math.sin(t * 0.6) * 0.45, 0)
                local eye = center + rot:VectorToWorldSpace(offset) + Vector3.new(0, math.sin(t * 1.6) * size.Y * 0.03, 0)
                cam.CFrame = CFrame.lookAt(eye, center)
            end)
        end
        return
    end

    -- Priority 3: モデルが届くまで自分のスレッドで待つ (ゲームのコールバックは使わない)
    if opts._waiting then return end
    task.spawn(function()
        for _ = 1, 40 do
            task.wait(0.5)
            if not scriptRunning or not pvFrame.Parent then return end
            -- 待っている間に別のペットへ切り替わっていたらやめる
            local want = pvFrame:GetAttribute("WantPet")
            if want ~= nil and want ~= petName then return end
            if pvFrame:FindFirstChild("ModelIcon") then return end
            if petModelLoaded(petName) then
                local retry = table.clone(opts)
                retry._waiting = true
                mount3DPetIcon(pvFrame, petName, retry)
                return
            end
        end
    end)
end

local function getPetImage(petName)
    if not petName or petName == "" or petName == "None" then return nil end
    if petImageCache[petName] ~= nil then
        return petImageCache[petName]
    end

    -- 3D レンダリング対象ペットの場合は 2D 画像を返さない (顔デカールが 2D として誤爆するのを完全防止)
    if is3DPet(petName) then
        petImageCache[petName] = false
        return nil
    end

    -- 1. PetVisualConfig からの取得 (通常ペットの Portrait / 2D全身 Image)
    if Mod.PetVisualConfig and Mod.PetVisualConfig[petName] then
        local v = Mod.PetVisualConfig[petName]
        if type(v.Portrait) == "string" and v.Portrait ~= "" then
            petImageCache[petName] = v.Portrait
            return v.Portrait
        end
        -- Icon == true かつ Model ~= true のものだけが正規の全身 2D 画像
        if type(v.Image) == "string" and v.Image ~= "" and v.Icon == true and v.Model ~= true then
            local numId = string.gsub(v.Image, "%D", "")
            if numId ~= "" and v.RectOffset == nil then
                local thumb = string.format("rbxthumb://type=Asset&id=%s&w=150&h=150", numId)
                petImageCache[petName] = thumb
                return thumb
            end
            petImageCache[petName] = v.Image
            return v.Image
        end
        if type(v.ImageGolden) == "string" and v.ImageGolden ~= "" and v.Icon == true and v.Model ~= true then
            petImageCache[petName] = v.ImageGolden
            return v.ImageGolden
        end
    end

    -- 2. OriginalPetCatalog からの取得
    if Mod.OriginalPetCatalog and Mod.OriginalPetCatalog[petName] then
        local cat = Mod.OriginalPetCatalog[petName]
        if type(cat.Image) == "string" and cat.Image ~= "" then
            petImageCache[petName] = cat.Image
            return cat.Image
        end
    end

    petImageCache[petName] = false
    return nil
end

-- ImageLabel に表示中のペット画像を外す
local function clearPetIcon(holder)
    if not holder then return end
    holder:SetAttribute("PetKey", nil)
    holder:SetAttribute("WantPet", nil)
    for _, child in ipairs(holder:GetChildren()) do
        if child:IsA("ViewportFrame") then
            child:Destroy()
        end
    end
    holder.Image = ""
    holder.ImageRectOffset = Vector2.zero
    holder.ImageRectSize = Vector2.zero
end

-- ImageLabel にペットの写真を出す: 2D 画像があれば画像、無ければゲーム公式の 3D アイコン
-- 同じペットなら何もしない (毎回作り直さない)
local function setPetIcon(holder, petName, opts)
    if not holder or type(petName) ~= "string" or petName == "" or petName == "None" then return end
    opts = opts or {}
    local key = string.format("%s|%s|%s", petName, tostring(opts.Tier or "Normal"), tostring(opts.Mutation or ""))
    if holder:GetAttribute("PetKey") == key then return end

    clearPetIcon(holder)
    holder:SetAttribute("PetKey", key)
    holder:SetAttribute("WantPet", petName)

    local img = getPetImage(petName)
    if img then
        holder.Image = img
        -- スプライトシートの画像は切り出し位置も合わせる
        local v = Mod.PetVisualConfig and Mod.PetVisualConfig[petName]
        if type(v) == "table" and img == v.Image and typeof(v.RectOffset) == "Vector2" and typeof(v.RectSize) == "Vector2" then
            holder.ImageRectOffset = v.RectOffset
            holder.ImageRectSize = v.RectSize
        end
        return
    end
    mount3DPetIcon(holder, petName, opts)
end

local function petIconReady(holder)
    return holder ~= nil and (holder.Image ~= ""
        or holder:FindFirstChild("PetViewport") ~= nil
        or holder:FindFirstChild("ModelIcon") ~= nil)
end

-- 所有しているノーマルペット一覧（装備中除外・ロック除外・シークレット保護対応）
local function getOwnedNormalPets()
    local data = getPlayerData()
    if not data or not data.Pets or not data.Pets.Owned then
        return {}
    end

    local equippedSet = {}
    if data.Pets.Equipped then
        for _, eqId in pairs(data.Pets.Equipped) do
            equippedSet[eqId] = true
        end
    end

    local speciesMap = {}
    for id, pet in pairs(data.Pets.Owned) do
        local tier = pet.Tier or "Normal"
        if tier == "Normal" and not pet.Locked and pet.Frozen == nil and (Golden.UseEquipped or not equippedSet[id]) then
            local isSecret = false
            if pet.Rarity and string.match(tostring(pet.Rarity), "Secret") then
                isSecret = true
            end

            if not (Golden.ProtectSecrets and isSecret) then
                local name = pet.Name
                if not speciesMap[name] then
                    speciesMap[name] = {
                        Name = name,
                        Count = 0,
                        Ids = {},
                        IsSecret = isSecret,
                        Rarity = pet.Rarity or "Common"
                    }
                end
                speciesMap[name].Count = speciesMap[name].Count + 1
                table.insert(speciesMap[name].Ids, id)
            end
        end
    end
    return speciesMap
end

local function buildGalleryItems(speciesMap)
    local req = Golden.PerCraft or 6
    local items = {}

    -- 所有ペットのモデルを LazyContent 経由で事前リクエスト (ストリーミング遅延解消)
    if Mod.LazyContent and Mod.LazyContent.Touch then
        isolated(function()
            for name in pairs(speciesMap) do
                Mod.LazyContent.Touch("Pets", name)
            end
        end)
    end

    for name, info in pairs(speciesMap) do
        local avail = info.Count - (Golden.KeepOne and 1 or 0)
        local possible = math.floor(avail / req)
        local img = getPetImage(name)

        local itemData = {
            Id = name,
            Name = name,
            Desc = string.format("x%d · %d ready", info.Count, math.max(possible, 0)),
            Tag = possible > 0 and Aozora.Colors.green or nil,
            Pixelated = false,
            Possible = possible,
            Count = info.Count,
            -- 青い丸 (dot) の生成を完全に防止し、四角いプレビュー枠を確実に用意
            Image = (img and img ~= "" and not img:find("102331087345952")) and img or ""
        }

        table.insert(items, itemData)
    end

    if #items == 0 then
        table.insert(items, {
            Id = "None",
            Name = "No Normal Pets",
            Desc = "Hatch eggs first",
            Image = "",
            Pixelated = false,
            Possible = 0,
            Count = 0
        })
    else
        table.sort(items, function(a, b)
            if a.Possible ~= b.Possible then
                return a.Possible > b.Possible
            end
            if a.Count ~= b.Count then
                return a.Count > b.Count
            end
            return a.Name < b.Name
        end)
    end

    return items
end

local function updateGallery3DIcons()
    -- ギャラリーはスクリプトのウィンドウの中だけにある。
    -- (以前は PlayerGui / CoreGui 全体も走査していて重く、ゲーム側のボタンにまでアイコンを入れることがあった)
    if not (Window and Window.Gui and Window.Gui.Parent) then return end
    local sources = { Window.Gui }

    local currentMap = getOwnedNormalPets()

    -- Diamond / Rainbow / Enchant の写真ギャラリー (Golden.ExtraGalleries)。
    -- 下の Golden 用の処理はタイルの番号で Golden の一覧を引くので、これらのタイルは先に処理して除外する
    local claimed = {}
    for _, g in ipairs(Golden.ExtraGalleries or {}) do
        pcall(function()
            local grid = g.Grid
            if not (grid and grid.Parent) then
                grid = nil
                for _, lbl in ipairs(Window.Gui:GetDescendants()) do
                    if lbl:IsA("TextLabel") and lbl.Text == g.Title and lbl.Parent and lbl.Parent.Parent then
                        for _, c in ipairs(lbl.Parent.Parent:GetChildren()) do
                            if c:IsA("Frame") and c:FindFirstChildOfClass("UIGridLayout") then grid = c end
                        end
                        if grid then break end
                    end
                end
                g.Grid = grid
            end
            if not grid then return end
            for _, btn in ipairs(grid:GetChildren()) do
                if btn:IsA("TextButton") then
                    claimed[btn] = true
                    local item = g.Gallery.Items[btn.LayoutOrder]
                    local pv = nil
                    for _, child in ipairs(btn:GetChildren()) do
                        if child:IsA("Frame") and child.AnchorPoint.X == 0.5 and child.AnchorPoint.Y == 0 then pv = child end
                    end
                    if item and item.Pet and pv then mount3DPetIcon(pv, item.Pet, { Tier = item.Tier }) end
                end
            end
        end)
    end

    for _, root in ipairs(sources) do
        pcall(function()
            for _, btn in ipairs(root:GetDescendants()) do
                if btn:IsA("TextButton") and not claimed[btn] then
                    local realPetName = nil
                    local pvFrame = nil

                    -- 1. 最重要: PetGallery.Items[LayoutOrder] から省略のない完全なペット名を特定
                    if Golden.Gallery and Golden.Gallery.Items and btn.LayoutOrder and Golden.Gallery.Items[btn.LayoutOrder] then
                        local gItem = Golden.Gallery.Items[btn.LayoutOrder]
                        if gItem and (gItem.Id or gItem.Name) then
                            realPetName = gItem.Id or gItem.Name
                        end
                    end

                    for _, child in ipairs(btn:GetChildren()) do
                        if child:IsA("Frame") and child.AnchorPoint.X == 0.5 and child.AnchorPoint.Y == 0 then
                            pvFrame = child
                        elseif child:IsA("TextLabel") and not realPetName then
                            local txt = child.Text
                            if txt and txt ~= "" and txt ~= "✓" and not string.find(txt, "owned") and not string.find(txt, "ready") then
                                -- 末尾の「...」を除去してインベントリ辞書と前方一致照合
                                local clean = string.gsub(txt, "%.+$", "")
                                if currentMap and currentMap[txt] then
                                    realPetName = txt
                                elseif currentMap then
                                    for k in pairs(currentMap) do
                                        if string.sub(k, 1, #clean) == clean then
                                            realPetName = k
                                            break
                                        end
                                    end
                                end
                                if not realPetName then
                                    realPetName = clean
                                end
                            end
                        end
                    end

                    if realPetName and pvFrame then
                        mount3DPetIcon(pvFrame, realPetName)
                    end
                end
            end
        end)
    end
end

local function buildPetDropdownOptions()
    local speciesMap = getOwnedNormalPets()
    local req = Golden.PerCraft or 6
    local list = {}
    for name, info in pairs(speciesMap) do
        local avail = info.Count - (Golden.KeepOne and 1 or 0)
        local possible = math.floor(avail / req)
        table.insert(list, {
            Name = name,
            Count = info.Count,
            Possible = possible,
            Text = string.format("%s (x%d | %d Golden ready)", name, info.Count, math.max(possible, 0))
        })
    end

    table.sort(list, function(a, b)
        if a.Possible ~= b.Possible then
            return a.Possible > b.Possible
        end
        if a.Count ~= b.Count then
            return a.Count > b.Count
        end
        return a.Name < b.Name
    end)

    local options = {}
    for _, item in ipairs(list) do
        table.insert(options, item.Text)
    end
    if #options == 0 then
        table.insert(options, "No Normal Pets")
    end
    return options
end

-- ------------------------------------------------------------------------
-- Golden Machine Location Helper
-- ------------------------------------------------------------------------
local function getGoldenMachineTarget()
    local CollectionService = game:GetService("CollectionService")

    -- 1. CollectionService "InteractionPoint" の "Golden" パッド (ゲーム正規の判定パッド)
    for _, pt in ipairs(CollectionService:GetTagged("InteractionPoint")) do
        if pt.Name == "Golden" or pt:GetAttribute("InteractionPointName") == "Golden" then
            if pt:IsA("BasePart") then
                return CFrame.new(pt.Position + Vector3.new(0, pt.Size.Y / 2 + 2.5, 0))
            elseif pt:IsA("Model") then
                local cf, sz = pt:GetBoundingBox()
                return CFrame.new(cf.Position + Vector3.new(0, sz.Y / 2 + 2.5, 0))
            end
        end
    end

    -- 2. workspace.InteractionPoints 内の Golden パッド
    local interactionFolder = workspace:FindFirstChild("InteractionPoints")
    if interactionFolder then
        local pt = interactionFolder:FindFirstChild("Golden")
        if pt then
            if pt:IsA("BasePart") then
                return CFrame.new(pt.Position + Vector3.new(0, pt.Size.Y / 2 + 2.5, 0))
            elseif pt:IsA("Model") then
                local cf, sz = pt:GetBoundingBox()
                return CFrame.new(cf.Position + Vector3.new(0, sz.Y / 2 + 2.5, 0))
            end
        end
    end

    -- 3. DialogCameraTargets を除外した workspace 内の実際の GoldenMachine モデル
    for _, child in ipairs(workspace:GetChildren()) do
        if child.Name ~= "DialogCameraTargets" and child.Name ~= "Camera" then
            if child.Name == "GoldenMachine" then
                if child:IsA("BasePart") then
                    return CFrame.new(child.Position + Vector3.new(0, child.Size.Y / 2 + 2.5, 0))
                elseif child:IsA("Model") then
                    local cf, sz = child:GetBoundingBox()
                    return CFrame.new(cf.Position + Vector3.new(0, sz.Y / 2 + 2.5, 0))
                end
            else
                local m = child:FindFirstChild("GoldenMachine", true)
                if m and not m:IsDescendantOf(workspace:FindFirstChild("DialogCameraTargets") or workspace) then
                    if m:IsA("BasePart") then
                        return CFrame.new(m.Position + Vector3.new(0, m.Size.Y / 2 + 2.5, 0))
                    elseif m:IsA("Model") then
                        local cf, sz = m:GetBoundingBox()
                        return CFrame.new(cf.Position + Vector3.new(0, sz.Y / 2 + 2.5, 0))
                    end
                end
            end
        end
    end

    return nil
end

local function teleportToGoldenMachine()
    local targetCF = getGoldenMachineTarget()
    local char = LocalPlayer.Character
    if targetCF and char and char:FindFirstChild("HumanoidRootPart") then
        local root = char.HumanoidRootPart
        char:PivotTo(targetCF)
        root.AssemblyLinearVelocity = Vector3.zero
        root.AssemblyAngularVelocity = Vector3.zero
        restoreCharacterCollisions()
        return true
    end
    return false
end

local function ensureAtGoldenMachine()
    local targetCF = getGoldenMachineTarget()
    local char = LocalPlayer.Character
    if targetCF and char and char:FindFirstChild("HumanoidRootPart") then
        local root = char.HumanoidRootPart
        if (root.Position - targetCF.Position).Magnitude > 6 then
            char:PivotTo(targetCF)
            root.AssemblyLinearVelocity = Vector3.zero
            root.AssemblyAngularVelocity = Vector3.zero
            restoreCharacterCollisions()
            task.wait(0.1)
            return true
        end
    end
    return false
end

local function craftAllEligiblePets()
    local speciesMap = getOwnedNormalPets()
    local req = Golden.PerCraft or 6
    local craftQueue = {}

    for name, info in pairs(speciesMap) do
        local avail = info.Count - (Golden.KeepOne and 1 or 0)
        local batches = math.floor(avail / req)
        if batches > 0 then
            table.insert(craftQueue, {
                Name = name,
                Batches = batches,
                Ids = info.Ids
            })
        end
    end

    if #craftQueue == 0 then
        return 0, 0
    end

    ensureAtGoldenMachine()

    local craftedTotal = 0
    local speciesCount = 0

    for _, entry in ipairs(craftQueue) do
        local idIdx = 1
        local craftedForSpecies = false
        for b = 1, entry.Batches do
            if not scriptRunning then break end
            local batchIds = {}
            for i = 1, req do
                table.insert(batchIds, entry.Ids[idIdx])
                idIdx = idIdx + 1
            end

            if Remotes.MachineCraft then
                pcall(function()
                    Remotes.MachineCraft:FireServer({
                        Action = "Craft",
                        Machine = "Golden",
                        PetIds = batchIds
                    })
                end)
                craftedTotal = craftedTotal + 1
                craftedForSpecies = true
                Golden.Crafted = Golden.Crafted + 1
            end
            task.wait(Golden.Delay)
        end
        if craftedForSpecies then
            speciesCount = speciesCount + 1
        end
    end

    return craftedTotal, speciesCount
end

-- ------------------------------------------------------------------------
-- Pet Index Reward Helpers (Auto Pet Index Reward Collector)
-- ------------------------------------------------------------------------
local claimAllIndexRewards = nil

run(function()
local DefaultIndexEggs = {
    "Basic", "Spotted", "Spiked", "Nimbus", "Sky", "Pumpkin",
    "Mushroom", "Mycelium", "Cactus", "Geode", "Crystal", "Void",
    "Volcanic", "Draconic", "Heaven", "30M Visits", "Secrets"
}

local function getAllIndexEggNames()
    local list = {}
    local seen = {}
    if Mod.PetIndexRewardConfig and type(Mod.PetIndexRewardConfig) == "table" then
        for k in pairs(Mod.PetIndexRewardConfig) do
            seen[k] = true
            table.insert(list, k)
        end
    end
    for _, egg in ipairs(DefaultIndexEggs) do
        if not seen[egg] then
            table.insert(list, egg)
        end
    end
    return list
end

claimAllIndexRewards = function()
    local count = 0
    if Remotes.IndexClaimAll then
        pcall(function() Remotes.IndexClaimAll:FireServer() end)
    end
    local eggs = getAllIndexEggNames()
    for _, eggName in ipairs(eggs) do
        if Remotes.IndexClaim then
            pcall(function()
                Remotes.IndexClaim:FireServer(eggName)
                count = count + 1
            end)
            task.wait(0.02)
        end
    end
    return count
end
end)

-- ------------------------------------------------------------------------
-- Quest Helpers (Auto Collect Quest Rewards)
-- ------------------------------------------------------------------------
local function getClaimableQuests()
    local data = getPlayerData()
    if not data or not data.Quests then
        return {}
    end

    local claimable = {}
    for questId, questState in pairs(data.Quests) do
        if type(questState) == "table" and questState.Claimed ~= true then
            local def = Mod.QuestConfig and Mod.QuestConfig.Definitions and Mod.QuestConfig.Definitions[questId]
            if not def or def.AutoClaim ~= true then
                local isComplete = false
                if questState.Completed == true then
                    isComplete = true
                elseif def and type(def.Goal) == "number" and (questState.Amount or 0) >= def.Goal then
                    isComplete = true
                end

                if isComplete then
                    table.insert(claimable, questId)
                end
            end
        end
    end
    return claimable
end

local function claimAllQuests()
    local claimable = getClaimableQuests()
    local claimedCount = 0
    for _, questId in ipairs(claimable) do
        if Remotes.ClaimQuest then
            local res = isolated(Remotes.ClaimQuest.InvokeServer, Remotes.ClaimQuest, { Quest = questId })
            if type(res) == "table" and res.Success == true then
                claimedCount = claimedCount + 1
            end
        end
        task.wait(0.04)
    end
    return claimedCount
end

-- ------------------------------------------------------------------------
-- Auto Tap Worker Loop (Max Performance)
-- ------------------------------------------------------------------------
task.spawn(function()
    while scriptRunning do
        if Farm.TapEnabled and Remotes.Tap then
            Farm.TapSeq = Farm.TapSeq + 1
            Remotes.Tap:FireServer({
                Auto = false,
                ClientSequence = Farm.TapSeq,
                Source = "button"
            })
            task.wait(Farm.TapDelay)
        else
            task.wait(0.05)
        end
    end
end)

-- ------------------------------------------------------------------------
-- Auto Rebirth Worker Loop (Max Performance)
-- ------------------------------------------------------------------------
task.spawn(function()
    while scriptRunning do
        if Farm.RebirthEnabled and Remotes.Rebirth then
            local targetSlot = nil
            local bestSlot, unlockedCount = getBestAffordableSlot()

            if Farm.RebirthMode == "Auto Max" then
                targetSlot = bestSlot
            else
                local slot = Farm.RebirthSlot or 1
                if slot <= unlockedCount then
                    local _, price = getRebirthSlotInfo(slot)
                    local data = getPlayerData()
                    local coins = data and World.Coins(data) or 0
                    if coins >= price then
                        targetSlot = slot
                    end
                end
            end

            if targetSlot and targetSlot >= 1 then
                -- 送ったらリバース回数が増えるのを待つ (データが変わる前に連打すると断られて、ずれる)
                local before = World.Rebirths(getPlayerData())
                Remotes.Rebirth:FireServer({
                    Index = targetSlot
                })
                local t0 = os.clock()
                repeat task.wait(0.05) until World.Rebirths(getPlayerData()) ~= before or os.clock() - t0 > 0.8
            else
                task.wait(0.05)
            end
        else
            task.wait(0.1)
        end
    end
end)

-- ------------------------------------------------------------------------
-- Auto Hatch Tracker Event Listeners
-- ------------------------------------------------------------------------
run(function()
local function onHatchResult(res)
    if type(res) ~= "table" or res.Success ~= true then return end
    local pets = type(res.Pets) == "table" and res.Pets or {}
    local count = tonumber(res.Opened) or #pets
    local ok, err = pcall(recordHatchEvent, res.Egg or hatchTracker.lastEggName, pets, count)
    if not ok then warn("[Larphub] hatch tracker: " .. tostring(err)) end
    if PetEquip.Enabled and PetEquip.OnHatch and PetEquip.EquipNow then
        task.spawn(function()
            task.wait(0.2)
            PetEquip.EquipNow()
        end)
    end
end

if Remotes.EggHatchResult then
    track(Remotes.EggHatchResult.OnClientEvent:Connect(onHatchResult))
end
if Remotes.ForcedHatchResult then
    track(Remotes.ForcedHatchResult.OnClientEvent:Connect(onHatchResult))
end
end)

-- ------------------------------------------------------------------------
-- Auto Hatch Worker Loop (Max Performance & Reliable TP)
-- ------------------------------------------------------------------------
task.spawn(function()
    while scriptRunning do
        if Hatch.Enabled and Remotes.EggHatch then
            local targetEgg = nil

            if Hatch.Mode == "Auto Best" then
                local best = getBestAffordableEgg(Hatch.Count)
                if best then
                    targetEgg = best.Name
                end
            else
                local cfg = nil
                for _, e in ipairs(EggList) do
                    if e.Name == Hatch.SelectedEgg then
                        cfg = e
                        break
                    end
                end
                if cfg and World.Blocked(cfg.World or "Main") then
                    targetEgg = nil -- 別の世界の卵 (その世界にいないと開けられない)
                elseif cfg and isEggUnlocked(cfg) then
                    targetEgg = cfg.Name
                else
                    targetEgg = Hatch.SelectedEgg
                end
            end

            hatchTracker.targetEgg = targetEgg

            if targetEgg and not Travel.Busy and not Defense.Active then
                -- 卵の目の前へ安全＆確実にテレポート
                pcall(function()
                    teleportToEgg(targetEgg)
                end)

                Hatch.Seq = Hatch.Seq + 1
                pcall(function()
                    Remotes.EggHatch:FireServer({
                        Egg = targetEgg,
                        Count = Hatch.Count,
                        Auto = true,
                        Seq = Hatch.Seq
                    })
                end)
                task.wait(Hatch.SkipAnim and 0.05 or 0.15)
            else
                task.wait(0.15)
            end
        else
            task.wait(0.1)
        end
    end
end)

-- ------------------------------------------------------------------------
-- Auto Golden Pet Worker Loop (Smart & Multi-Mode)
-- ------------------------------------------------------------------------
-- Golden マシンへ行く前にいた場所へ戻る (Come Back After)
Golden.GoBack = function()
    local back = Golden.BackCF
    Golden.BackCF = nil
    if not back or Golden.ReturnAfter == false then return end
    local char = LocalPlayer.Character
    local hrp = getHRP()
    if char and hrp and (hrp.Position - back.Position).Magnitude > 3 then
        char:PivotTo(back)
        hrp.AssemblyLinearVelocity = Vector3.zero
        restoreCharacterCollisions()
    end
end

task.spawn(function()
    while scriptRunning do
        if Golden.Enabled and Remotes.MachineCraft and not Travel.Busy and not Defense.Active then
            local speciesMap = getOwnedNormalPets()
            local req = Golden.PerCraft or 6
            local targetName = nil

            if Golden.TargetMode == "All Pets" then
                -- 全種自動クラフト: クラフト可能数が足りているペットを検出（余剰所持数が多い順）
                local bestName = nil
                local maxAvail = 0
                for name, info in pairs(speciesMap) do
                    local avail = info.Count - (Golden.KeepOne and 1 or 0)
                    if avail >= req and avail > maxAvail then
                        maxAvail = avail
                        bestName = name
                    end
                end
                targetName = bestName
            else
                -- 指定ペットのみクラフト (他のペットには絶対触れない)
                if Golden.SelectedPet and speciesMap[Golden.SelectedPet] then
                    local avail = speciesMap[Golden.SelectedPet].Count - (Golden.KeepOne and 1 or 0)
                    if avail >= req then
                        targetName = Golden.SelectedPet
                    end
                end
            end

            if targetName and speciesMap[targetName] then
                local avail = speciesMap[targetName].Count - (Golden.KeepOne and 1 or 0)
                if avail >= req then
                    local idsToCraft = {}
                    for i = 1, req do
                        table.insert(idsToCraft, speciesMap[targetName].Ids[i])
                    end

                    if Golden.GoToMachine ~= false and not World.Blocked("Main") then
                        local hrp0 = getHRP()
                        local before = hrp0 and hrp0.CFrame
                        if ensureAtGoldenMachine() and not Golden.BackCF then Golden.BackCF = before end
                    end

                    Remotes.MachineCraft:FireServer({
                        Action = "Craft",
                        Machine = "Golden",
                        PetIds = idsToCraft
                    })

                    Golden.Crafted = Golden.Crafted + 1

                    if PetEquip.Enabled and PetEquip.OnGolden and PetEquip.EquipNow then
                        task.spawn(function()
                            task.wait(0.2)
                            PetEquip.EquipNow()
                        end)
                    end

                    -- 目標作成数に到達した場合は自動停止
                    if Golden.LimitMode == "Custom Count" and Golden.Crafted >= Golden.TargetCount then
                        Golden.Enabled = false
                        if Golden.Toggle and Golden.Toggle.Set then
                            onUi(function() Golden.Toggle:Set(false) end)
                        end
                        if Webhook then
                            pcall(function() Webhook:OnGoldenDone(Golden.Crafted, true) end)
                        end
                        notify({
                            Title = "Auto Golden",
                            Content = string.format("Reached target of %d Golden pets!", Golden.TargetCount),
                            Type = "Success",
                            Duration = 3
                        })
                    end

                    task.wait(Golden.Delay)
                else
                    task.wait(0.4)
                end
            else
                -- 作成可能なペットが現在インベントリにない場合
                if Golden.BackCF then Golden.GoBack() end
                if Golden.LimitMode == "Custom Count" and Golden.Crafted > 0 then
                    Golden.Enabled = false
                    if Golden.Toggle and Golden.Toggle.Set then
                        onUi(function() Golden.Toggle:Set(false) end)
                    end
                    if Webhook then
                        pcall(function() Webhook:OnGoldenDone(Golden.Crafted, false) end)
                    end
                    notify({
                        Title = "Auto Golden",
                        Content = string.format("Crafted %d Golden pets (no more eligible pets).", Golden.Crafted),
                        Type = "Info",
                        Duration = 3
                    })
                end
                task.wait(0.5)
            end
        else
            if Golden.BackCF and not Golden.Enabled then Golden.GoBack() end
            task.wait(0.2)
        end
    end
end)

-- ------------------------------------------------------------------------
-- Auto Pet Index Reward Collector Worker Loop
-- ------------------------------------------------------------------------
task.spawn(function()
    while scriptRunning do
        if Farm.IndexEnabled then
            claimAllIndexRewards()
            task.wait(Farm.IndexInterval)
        else
            task.wait(0.5)
        end
    end
end)

-- ------------------------------------------------------------------------
-- Auto Collect Quest Rewards Worker Loop (Max Performance)
-- ------------------------------------------------------------------------
task.spawn(function()
    while scriptRunning do
        if Farm.QuestsEnabled and Remotes.ClaimQuest then
            local claimable = getClaimableQuests()
            for _, questId in ipairs(claimable) do
                if not Farm.QuestsEnabled or not scriptRunning then break end
                isolated(Remotes.ClaimQuest.InvokeServer, Remotes.ClaimQuest, { Quest = questId })
                task.wait(0.04)
            end
            task.wait(Farm.QuestInterval)
        else
            task.wait(0.5)
        end
    end
end)

-- ------------------------------------------------------------------------
-- Auto ClickerChest & Breakable Helper Functions & Worker
-- ------------------------------------------------------------------------
local blacklistedTargets = {} -- [Instance] = expireTimestamp

local function getChestCFrame(chest)
    if not chest or not chest.Parent then return nil end
    if chest:IsA("Model") then
        if chest.PrimaryPart and chest.PrimaryPart:IsA("BasePart") then
            return chest.PrimaryPart.CFrame
        end
        -- 主要パーツ優先解決 (再帰検索で子モデル内も完全検出)
        for _, partName in ipairs({"Hitbox", "RootPart", "Root", "Main", "Base", "Chest", "Box", "Part", "ClickerChest"}) do
            local p = chest:FindFirstChild(partName, true)
            if p and p:IsA("BasePart") then
                return p.CFrame
            end
        end
        local s, cf = pcall(function() return chest:GetPivot() end)
        if s and cf and cf ~= CFrame.identity then
            return cf
        end
        local bp = chest:FindFirstChildWhichIsA("BasePart", true)
        if bp then return bp.CFrame end
        local ok, bbCF = pcall(function() return chest:GetBoundingBox() end)
        if ok and bbCF and bbCF ~= CFrame.identity then
            return bbCF
        end
    elseif chest:IsA("BasePart") then
        return chest.CFrame
    end
    local rest = chest:GetAttribute("BreakableRest")
    if typeof(rest) == "CFrame" then
        return rest
    end
    return nil
end

-- 壊せる対象判定 (BreakableConfig & BreakableController 仕様に完全準拠)
local function isBreakableTarget(obj)
    if not obj or not obj.Parent then return false end

    local name = obj.Name:lower()

    -- 1. 壊せないチェスト・施設・報酬チェストを完全に除外 (TapChest, GroupChest, VIPChest, DailyChest等)
    if name:find("tapchest") or CollectionService:HasTag(obj, "TapChest") then
        return false
    end
    if name:find("group") or name:find("vip") or name:find("free") or name:find("daily") or name:find("reward") or name:find("claim") then
        return false
    end
    if name:find("shop") or name:find("portal") or name:find("egg") or name:find("machine") or name:find("ui") or name:find("gui") or name:find("backdrop") or name:find("sign") or name:find("opening") then
        return false
    end

    -- 2. ブラックリスト判定 (破壊済み・スタックした対象のクールダウン除外)
    local blTime = blacklistedTargets[obj]
    if blTime then
        if os.clock() < blTime then
            return false
        else
            blacklistedTargets[obj] = nil
        end
    end

    -- 3. 破壊済み・消滅済みチェック (多重属性フラグ対応)
    for _, attr in ipairs({"BreakableBroken", "Broken", "Despawned", "BreakableDespawned", "Dead", "Destroyed"}) do
        if obj:GetAttribute(attr) == true then return false end
    end

    -- 4. HPチェック (HPが0以下なら既に死亡)
    local hp = obj:GetAttribute("BreakableHealth") or obj:GetAttribute("Health") or obj:GetAttribute("Hp") or obj:GetAttribute("Hits")
    if hp ~= nil and hp <= 0 then return false end

    local hum = obj:FindFirstChildOfClass("Humanoid")
    if hum and hum.Health <= 0 then return false end

    -- 5. 所有者チェック (他プレイヤーの個人ブレイクアブルは除外)
    local owner = obj:GetAttribute("BreakableOwner") or obj:GetAttribute("Owner")
    if owner ~= nil and owner ~= LocalPlayer.UserId and owner ~= LocalPlayer.Name then return false end

    -- 6. 正規ブレイクアブルの判定 (BreakableConfig & BreakableController 準拠)
    -- (a) ゲーム公式の "Breakable" タグ (雲、キノコ、カボチャ、メテオ、壊せる全チェスト)
    if CollectionService:HasTag(obj, "Breakable") then
        return Chest.Allowed == nil or Chest.Allowed(obj)
    end

    -- (b) Workspace.Breakables フォルダ直下のオブジェクト
    if obj.Parent and obj.Parent.Name == "Breakables" then
        return Chest.Allowed == nil or Chest.Allowed(obj)
    end

    -- (c) BreakableHealth / BreakableType / BreakableRest 属性を持っている
    if hp ~= nil or obj:GetAttribute("BreakableType") ~= nil or obj:GetAttribute("BreakableRest") ~= nil then
        return Chest.Allowed == nil or Chest.Allowed(obj)
    end

    -- (d) 厳密に "ClickerChest" という名前のモデル (TS2 専用壊せるチェスト)
    if (name == "clickerchest" or name:find("^clickerchest")) and not name:find("tapchest") then
        return Chest.Allowed == nil or Chest.Allowed(obj)
    end

    return false
end

-- ClickerChest の動的追跡テーブル (Workspace 全体から即時・漏れなく追尾)
local registeredClickerChests = {}

local function registerClickerChest(obj)
    if not obj or not obj:IsA("Model") then return end
    local name = obj.Name:lower()
    if (name == "clickerchest" or name:find("^clickerchest")) and not name:find("tapchest") then
        registeredClickerChests[obj] = true
    end
end

task.spawn(function()
    for _, desc in ipairs(Workspace:GetDescendants()) do
        registerClickerChest(desc)
    end
    track(Workspace.DescendantAdded:Connect(function(desc)
        registerClickerChest(desc)
    end))
    track(Workspace.DescendantRemoving:Connect(function(desc)
        registeredClickerChests[desc] = nil
    end))
end)

-- 候補オブジェクト収集 (Workspace 全体を無駄に探索せず、Breakable & ClickerChest を超高速抽出)
local function getCandidateBreakables()
    local candidates = {}
    local seen = {}

    local function add(obj)
        if obj and not seen[obj] then
            seen[obj] = true
            table.insert(candidates, obj)
        end
    end

    -- 1. CollectionService "Breakable" タグ (ゲーム公式タグ: 壊せる全オブジェクト)
    for _, obj in ipairs(CollectionService:GetTagged("Breakable")) do
        add(obj)
    end

    -- 2. Workspace.Breakables フォルダ直下のオブジェクト
    local breakables = Workspace:FindFirstChild("Breakables")
    if breakables then
        for _, obj in ipairs(breakables:GetChildren()) do
            add(obj)
        end
    end

    -- 3. Workspace 全体から動的追跡されている ClickerChest モデル (高速参照)
    for obj in pairs(registeredClickerChests) do
        if obj.Parent then
            add(obj)
        else
            registeredClickerChests[obj] = nil
        end
    end

    -- 4. 念のためのフォールバック検索 (Workspace 直下および島内フォルダ)
    for _, obj in ipairs(Workspace:GetChildren()) do
        local name = obj.Name:lower()
        if (name == "clickerchest" or name:find("^clickerchest")) and not name:find("tapchest") then
            add(obj)
        end
    end

    local islandsFolder = Workspace:FindFirstChild("Ts2Islands") or Workspace:FindFirstChild("IslandParts") or Workspace:FindFirstChild("Island")
    if islandsFolder then
        for _, island in ipairs(islandsFolder:GetChildren()) do
            for _, obj in ipairs(island:GetChildren()) do
                local name = obj.Name:lower()
                if (name == "clickerchest" or name:find("^clickerchest")) and not name:find("tapchest") then
                    add(obj)
                end
            end
        end
    end

    return candidates
end

-- 通常探索 (指定範囲内)
local function getTargetChests()
    local hrp = getHRP()
    if not hrp then return {} end
    local myPos = hrp.Position

    local targets = {}
    local candidates = getCandidateBreakables()

    for _, obj in ipairs(candidates) do
        if isBreakableTarget(obj) then
            local cf = getChestCFrame(obj)
            if cf then
                local dist = (myPos - cf.Position).Magnitude
                if dist <= Chest.MaxDistance then
                    table.insert(targets, {
                        object = obj,
                        cf = cf,
                        dist = dist
                    })
                end
            end
        end
    end

    table.sort(targets, function(a, b)
        if Chest.Before then return Chest.Before(a, b) end
        return a.dist < b.dist
    end)

    return targets
end

-- 全島探索 (常に探すモード用)
local function getAllChestsGlobal()
    local hrp = getHRP()
    if not hrp then return {} end
    local myPos = hrp.Position

    local targets = {}
    local candidates = getCandidateBreakables()

    for _, obj in ipairs(candidates) do
        if isBreakableTarget(obj) then
            local cf = getChestCFrame(obj)
            if cf then
                local dist = (myPos - cf.Position).Magnitude
                table.insert(targets, {
                    object = obj,
                    cf = cf,
                    dist = dist
                })
            end
        end
    end

    table.sort(targets, function(a, b)
        if Chest.Before then return Chest.Before(a, b) end
        return a.dist < b.dist
    end)

    return targets
end

-- 解放済み島のリスト取得
local function getUnlockedIslandsList()
    local unlocked = { "Spawn" }
    local data = getPlayerData()
    local unlockedMap = (data and data.Progression and data.Progression.UnlockedIslands) or {}

    -- World 2 (Time Rift) にいる時は World 2 の島を回る
    if World.Key(data) == "TimeRift" then
        local list = { "World 2 Spawn" }
        local rift = {}
        local cfg = Mod.RiftIslandConfig and Mod.RiftIslandConfig.Islands
        if type(cfg) ~= "table" then cfg = { ["Prehistoric Island"] = { Order = 1 }, ["Ice Age"] = { Order = 2 } } end
        for name, v in pairs(cfg) do
            if unlockedMap[name] == true then table.insert(rift, { name, tonumber(v.Order) or 9 }) end
        end
        table.sort(rift, function(a, b) return a[2] < b[2] end)
        for _, r in ipairs(rift) do table.insert(list, r[1]) end
        return list
    end

    local ordered = {
        "Sky Island", "Autumn", "Mushroom", "Desert", "Crystal Cave", "Shadow Realm", "Volcano", "Heaven"
    }
    for _, islandName in ipairs(ordered) do
        if unlockedMap[islandName] == true then
            table.insert(unlocked, islandName)
        end
    end
    return unlocked
end

-- 各島の着地座標 (Landing CFrame)
local function getIslandLandingCFrame(islandName)
    -- World 2 のスポーン: 床の高さが分からないので、上から下へ光線を飛ばして床を探す
    if islandName == "World 2 Spawn" then
        local base = IslandLandingPositions["World 2 Spawn"]
        pcall(function() LocalPlayer:RequestStreamAroundAsync(base, 3) end)
        local params = RaycastParams.new()
        params.FilterType = Enum.RaycastFilterType.Exclude
        params.FilterDescendantsInstances = { LocalPlayer.Character }
        local hit = Workspace:Raycast(base + Vector3.new(0, 400, 0), Vector3.new(0, -900, 0), params)
        if hit then return CFrame.new(hit.Position + Vector3.new(0, 5, 0)) end
        return CFrame.new(base)
    end
    if islandName == "Spawn" then
        local spawnFloor = Workspace:FindFirstChild("SpawnFloor") or Workspace:FindFirstChild("Spawn")
        if spawnFloor and spawnFloor:IsA("BasePart") then
            return spawnFloor.CFrame + Vector3.new(0, 5, 0)
        end
        return CFrame.new(0, 10, 0)
    end

    -- 1. IslandLandings モジュール (CFrame / Vector3 / { Position = } のどれでも受け付ける)
    local entry = type(Mod.IslandLandings) == "table" and Mod.IslandLandings[islandName] or nil
    local entryPos = nil
    if typeof(entry) == "CFrame" then
        entryPos = entry.Position
    elseif typeof(entry) == "Vector3" then
        entryPos = entry
    elseif type(entry) == "table" and typeof(entry.Position) == "Vector3" then
        entryPos = entry.Position
    end
    entryPos = entryPos or IslandLandingPositions[islandName]
    if entryPos then
        return CFrame.new(entryPos + Vector3.new(0, 5, 0))
    end

    -- 2. Workspace.IslandParts
    local islandParts = Workspace:FindFirstChild("IslandParts")
    if islandParts then
        local part = islandParts:FindFirstChild(islandName)
        if part and part:IsA("BasePart") then
            return part.CFrame + Vector3.new(0, part.Size.Y / 2 + 5, 0)
        end
    end

    -- 3. 固定定義
    local fallbacks = {
        ["Sky Island"] = Vector3.new(1, -60, -1915),
        ["Autumn"] = Vector3.new(-38, 872, -1728),
        ["Mushroom"] = Vector3.new(-200, 2000, -1939),
        ["Desert"] = Vector3.new(-180, 3616, -1819),
        ["Crystal Cave"] = Vector3.new(58, 5438, -2003),
        ["Shadow Realm"] = Vector3.new(150, 7668, -1986),
        ["Volcano"] = Vector3.new(-149, 11060, -1998),
        ["Heaven"] = Vector3.new(-174, 15333, -1970),
    }
    if fallbacks[islandName] then
        return CFrame.new(fallbacks[islandName] + Vector3.new(0, 5, 0))
    end

    return nil
end

-- スムーズ Tween TP (移動中に先行攻撃 & 超近距離マイクロTweenで最高効率)
local function tweenTo(targetCF, speed, targetObj)
    local char = LocalPlayer.Character
    if not char then return false end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    if not hrp then return false end

    local dist = (hrp.Position - targetCF.Position).Magnitude
    Chest.CurrentDist = dist

    -- 超近距離 (< 18 studs) の場合はマイクロTweenで瞬時に移動 (0.04s)
    local duration
    if dist < 18 then
        duration = 0.04
    else
        duration = math.max(dist / math.max(speed, 10), 0.05)
    end

    local tweenInfo = TweenInfo.new(duration, Enum.EasingStyle.Linear, Enum.EasingDirection.Out)

    if currentTween then
        pcall(function() currentTween:Cancel() end)
        currentTween = nil
    end

    currentTween = TweenService:Create(hrp, tweenInfo, { CFrame = targetCF })
    currentTween:Play()

    -- Tween 中は Noclip & 落下速度ゼロ化 (重力で奈落に落ちるのを完全防止)
    -- かつ 14 studs 以内に到達したら着地完了を待たずに即タップ先行攻撃開始 (最高効率)
    local noclipConn = RunService.Stepped:Connect(function()
        if not Chest.BreakEnabled or Travel.Busy then return end
        if char then
            for _, p in ipairs(char:GetDescendants()) do
                if p:IsA("BasePart") then
                    p.CanCollide = false
                end
            end
        end
        if hrp then
            hrp.AssemblyLinearVelocity = Vector3.zero
            if targetObj and targetObj.Parent and isBreakableTarget(targetObj) then
                local currentCF = getChestCFrame(targetObj)
                if currentCF then
                    local currentDist = (hrp.Position - currentCF.Position).Magnitude
                    Chest.CurrentDist = currentDist
                    -- TapRange (14 studs) 以内に接近したら先行攻撃！ (ClickerChest & Button 同時送信)
                    if currentDist <= 14 and Remotes.Tap then
                        Farm.TapSeq = Farm.TapSeq + 1
                        pcall(function()
                            Remotes.Tap:FireServer({
                                Auto = false,
                                ClientSequence = Farm.TapSeq,
                                Source = "ClickerChest"
                            })
                        end)
                        pcall(function()
                            Remotes.Tap:FireServer({
                                Auto = false,
                                ClientSequence = Farm.TapSeq,
                                Source = "Button"
                            })
                        end)
                    end
                end
            end
        end
    end)

    local completed = false
    local doneConn = currentTween.Completed:Connect(function()
        completed = true
    end)

    while not completed and Chest.BreakEnabled and scriptRunning and not Travel.Busy do
        -- 移動中に誰かに壊されたり消滅した場合は即座に Tween を中断して次のターゲットへ！
        if targetObj and not isBreakableTarget(targetObj) then
            pcall(function() currentTween:Cancel() end)
            break
        end
        task.wait(0.02)
    end

    if doneConn then doneConn:Disconnect() end
    if noclipConn then noclipConn:Disconnect() end
    currentTween = nil
    restoreCharacterCollisions()

    return completed
end

-- ターゲット破壊＆リアルタイム追尾処理 (イベント駆動型 0ms 即時検知 & 跳ねるモブ追尾 & キャッシュ高速連打)
local function breakTarget(targetObj, initialCF)
    local startTime = os.clock()
    local lastHp = targetObj:GetAttribute("BreakableHealth") or targetObj:GetAttribute("Health") or targetObj:GetAttribute("Hp") or targetObj:GetAttribute("Hits")
    local lastHpTime = os.clock()
    local char = LocalPlayer.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")

    local isBroken = false

    -- 状態同期
    Chest.StatusCode = "BREAKING"
    Chest.CurrentTargetName = targetObj.Name
    Chest.MaxHp = targetObj:GetAttribute("BreakableMaxHealth") or targetObj:GetAttribute("MaxHealth") or lastHp or 0
    Chest.CurrentHp = lastHp or Chest.MaxHp

    -- プロンプト・当たり判定キャッシュ (毎フレームの走査負荷をゼロ化し最高FPS/RPS維持)
    local prompts = {}
    local detectors = {}
    local touchParts = {}
    for _, item in ipairs(targetObj:GetDescendants()) do
        if item:IsA("ProximityPrompt") then
            table.insert(prompts, item)
        elseif item:IsA("ClickDetector") then
            table.insert(detectors, item)
        elseif item:IsA("BasePart") then
            table.insert(touchParts, item)
        end
    end

    -- イベント駆動: 破壊完了を 0ms で検知するシグナル群
    local conns = {}
    local function markBroken()
        isBroken = true
        Chest.CurrentHp = 0
    end

    -- 1. 多重属性の破壊フラグ監視
    for _, attrName in ipairs({"BreakableBroken", "Broken", "Despawned", "BreakableDespawned", "Dead", "Destroyed"}) do
        pcall(function()
            table.insert(conns, targetObj:GetAttributeChangedSignal(attrName):Connect(function()
                if targetObj:GetAttribute(attrName) == true then
                    markBroken()
                end
            end))
        end)
    end

    -- 2. HP 属性変化の監視
    for _, hpName in ipairs({"BreakableHealth", "Health", "Hp", "Hits"}) do
        pcall(function()
            table.insert(conns, targetObj:GetAttributeChangedSignal(hpName):Connect(function()
                local curHp = targetObj:GetAttribute(hpName)
                if curHp ~= nil then
                    Chest.CurrentHp = curHp
                    if curHp <= 0 then
                        markBroken()
                    elseif lastHp ~= nil and curHp < lastHp then
                        lastHp = curHp
                        lastHpTime = os.clock()
                    end
                end
            end))
        end)
    end

    -- 3. Humanoid 監視 (モブや特定モデル)
    local hum = targetObj:FindFirstChildOfClass("Humanoid")
    if hum then
        table.insert(conns, hum.Died:Connect(markBroken))
        table.insert(conns, hum.HealthChanged:Connect(function(newH)
            Chest.CurrentHp = newH
            if newH <= 0 then markBroken() end
        end))
    end

    -- 4. AncestryChanged (オブジェクト消去)
    table.insert(conns, targetObj.AncestryChanged:Connect(function()
        if not targetObj.Parent then
            markBroken()
        end
    end))

    -- リアルタイム追尾 (IslandBreakableのジャンプや逃亡を検知して追従)
    local lastTargetPos = nil
    local chaseConn = RunService.Stepped:Connect(function()
        if not Chest.BreakEnabled or Travel.Busy or isBroken or not targetObj.Parent then return end
        if hrp then
            local currentTargetCF = getChestCFrame(targetObj)
            if currentTargetCF then
                local chestPos = currentTargetCF.Position
                local moved = (not lastTargetPos) or ((chestPos - lastTargetPos).Magnitude > 0.6)
                lastTargetPos = chestPos

                local desiredCF = CFrame.new(chestPos + Vector3.new(0, Chest.OffsetHeight, 0), chestPos)
                local distFromDesired = (hrp.Position - desiredCF.Position).Magnitude

                -- ターゲットが実際に移動したか、自身がターゲットから大きく離れた場合のみ追尾再調整
                if moved or distFromDesired > 3.0 then
                    if char then
                        for _, p in ipairs(char:GetDescendants()) do
                            if p:IsA("BasePart") then p.CanCollide = false end
                        end
                    end
                    hrp.CFrame = hrp.CFrame:Lerp(desiredCF, 0.4)
                    hrp.AssemblyLinearVelocity = Vector3.zero
                else
                    -- 静止している場合は衝突判定を復元し、ピクピク振動を完全停止
                    restoreCharacterCollisions()
                    hrp.AssemblyLinearVelocity = Vector3.zero
                    hrp.AssemblyAngularVelocity = Vector3.zero
                end
                Chest.CurrentDist = (hrp.Position - chestPos).Magnitude
            elseif initialCF then
                hrp.CFrame = initialCF
                hrp.AssemblyLinearVelocity = Vector3.zero
            end
        end
    end)

    while Chest.BreakEnabled and scriptRunning and not Travel.Busy and targetObj.Parent and not isBroken do
        -- 破壊・消滅属性フラグチェック
        for _, attr in ipairs({"BreakableBroken", "Broken", "Despawned", "BreakableDespawned", "Dead", "Destroyed"}) do
            if targetObj:GetAttribute(attr) == true then
                markBroken()
                break
            end
        end
        if isBroken then break end

        local hp = targetObj:GetAttribute("BreakableHealth") or targetObj:GetAttribute("Health") or targetObj:GetAttribute("Hp") or targetObj:GetAttribute("Hits")
        if hp ~= nil then
            Chest.CurrentHp = hp
            if hp <= 0 then
                markBroken()
                break
            end
        end

        local now = os.clock()
        -- タイムアウト判定
        if now - startTime > Chest.BreakTimeout then
            blacklistedTargets[targetObj] = now + 15
            break
        end

        -- フェイルセーフ: 叩いているのに 2.0 秒間 HP が一切減らない場合はスタック防止のためスキップ
        if lastHp ~= nil and hp ~= nil then
            if hp >= lastHp and (now - lastHpTime) > 2.0 then
                blacklistedTargets[targetObj] = now + 20
                break
            end
        end

        -- 1. TapService.TapRequested (最高速バーストタップ送信: 3系統同時送信でDPS最大化)
        if Remotes.Tap then
            Farm.TapSeq = Farm.TapSeq + 1
            pcall(function()
                Remotes.Tap:FireServer({
                    Auto = false,
                    ClientSequence = Farm.TapSeq,
                    Source = "ClickerChest"
                })
            end)
            pcall(function()
                Remotes.Tap:FireServer({
                    Auto = false,
                    ClientSequence = Farm.TapSeq,
                    Source = "Button"
                })
            end)
            pcall(function()
                Remotes.Tap:FireServer({
                    Auto = false,
                    ClientSequence = Farm.TapSeq,
                    Source = "screen_tap"
                })
            end)
        end

        -- 2. ProximityPrompt / ClickDetector トリガー (キャッシュ済み)
        for _, item in ipairs(prompts) do
            pcall(function() fireproximityprompt(item) end)
        end
        for _, item in ipairs(detectors) do
            pcall(function() fireclickdetector(item) end)
        end

        -- 3. 全接触パーツへのタッチ送信
        if hrp then
            for _, tp in ipairs(touchParts) do
                pcall(function()
                    firetouchinterest(hrp, tp, 0)
                    firetouchinterest(hrp, tp, 1)
                end)
            end
        end

-- 4. 破壊完了チェックは属性変化 & AncestryChanged により 0ms 即時検知

        task.wait(Chest.TapDelay)
    end

    -- シグナルと追尾の切断
    for _, c in ipairs(conns) do
        pcall(function() c:Disconnect() end)
    end
    if chaseConn then chaseConn:Disconnect() end
    restoreCharacterCollisions()

    -- 破壊完了時は 10 秒間ブラックリストに登録 (ゲーム側の 1.5秒爆発アニメーション中の再タゲを完全防止)
    if isBroken or not targetObj.Parent or (targetObj:GetAttribute("BreakableHealth") or 1) <= 0 then
        blacklistedTargets[targetObj] = os.clock() + 10
        Chest.BrokenCount = Chest.BrokenCount + 1
        if Chest.OnBroken then pcall(Chest.OnBroken, targetObj) end
        Chest.CurrentHp = 0
    end
end

-- Auto ClickerChest & Mobs Worker Loop (常に Tween TP して破壊 & 即座に次へ)
task.spawn(function()
    while scriptRunning do
        if Chest.BreakEnabled and not Travel.Busy and not Defense.Active then
            -- 常に探すモード (Island Hopper) の場合は全島のターゲットを探索
            local targets = Chest.IslandHopper and getAllChestsGlobal() or getTargetChests()

            if #targets > 0 then
                local t = targets[1]
                local targetObj = t.object
                local cf = t.cf

                Chest.StatusCode = "TRACKING"
                Chest.CurrentTargetName = targetObj.Name
                Chest.CurrentDist = t.dist

                -- 対象の位置へ Tween TP (高さオフセット付き)
                local targetCF = CFrame.new(cf.Position + Vector3.new(0, Chest.OffsetHeight, 0), cf.Position)
                Chest.StatusText = string.format("Tracking: %s (%.0f studs)", targetObj.Name, t.dist)

                -- 近距離 (<= 14 studs) は既に攻撃射程内！Tween待機をスキップして即座に破壊開始！
                local reached = true
                if t.dist > 14 then
                    reached = tweenTo(targetCF, Chest.TweenSpeed, targetObj)
                end

                if reached and Chest.BreakEnabled and targetObj.Parent and isBreakableTarget(targetObj) then
                    Chest.StatusText = string.format("Breaking: %s", targetObj.Name)
                    -- 0ms 即時検知付き破壊処理
                    breakTarget(targetObj, targetCF)
                end

                if Chest.DelayBetween > 0 and Chest.BreakEnabled then
                    task.wait(Chest.DelayBetween)
                end
            else
                -- 周囲・全域にターゲットが見つからない場合
                if Chest.IslandHopper then
                    -- 解放済みの島を順にホッピングして行き来する
                    local unlockedIslands = getUnlockedIslandsList()
                    if Chest.FilterHop then
                        local okF, filtered = pcall(Chest.FilterHop, unlockedIslands)
                        if okF and type(filtered) == "table" then unlockedIslands = filtered end
                    end
                    if #unlockedIslands > 0 then
                        Chest.HopIndex = (Chest.HopIndex % #unlockedIslands) + 1
                        local nextIsland = unlockedIslands[Chest.HopIndex]
                        local landingCF = getIslandLandingCFrame(nextIsland)
                        if landingCF then
                            Chest.StatusCode = "HOPPING"
                            Chest.CurrentTargetName = nextIsland
                            Chest.StatusText = string.format("Hopping Island -> %s", nextIsland)
                            tweenTo(landingCF, Chest.TweenSpeed, nil)
                            if Chest.HopDelay > 0 and Chest.BreakEnabled then
                                task.wait(Chest.HopDelay)
                            end
                        else
                            task.wait(0.3)
                        end
                    else
                        Chest.StatusCode = "IDLE"
                        Chest.CurrentTargetName = "Searching..."
                        Chest.StatusText = "Searching for Chests & Breakables..."
                        Chest.CurrentTargetName = Chest.TargetMode == "Mobs Only" and L("敵が出るのを待っています") or "Searching..."
                        task.wait(0.4)
                    end
                else
                    Chest.StatusCode = "IDLE"
                    Chest.CurrentTargetName = "Searching..."
                    Chest.StatusText = "Searching in range..."
                    task.wait(0.4)
                end
            end
        else
            Chest.StatusCode = "IDLE"
            Chest.CurrentTargetName = "None"
            Chest.StatusText = "Idle"
            Chest.CurrentHp = 0
            Chest.MaxHp = 0
            task.wait(0.3)
        end
    end
end)

-- ------------------------------------------------------------------------
-- Auto Equip Best Helpers & Worker Loop
-- ------------------------------------------------------------------------
run(function()
PetEquip.EquipNow = function(mode)
    local targetMode = mode or PetEquip.Mode or "Clicks"
    if PetEquip.ActionRemote then
        pcall(function()
            PetEquip.ActionRemote:FireServer({
                Action = "EquipBest",
                Mode = targetMode,
            })
        end)
        PetEquip.LastTime = os.clock()
        return true
    end
    return false
end

PetEquip.UnequipAll = function()
    if PetEquip.ActionRemote then
        pcall(function()
            PetEquip.ActionRemote:FireServer({
                Action = "UnequipAll",
            })
        end)
        return true
    end
    return false
end

task.spawn(function()
    while scriptRunning do
        if PetEquip.Enabled and PetEquip.ActionRemote then
            local now = os.clock()
            if now - PetEquip.LastTime >= (PetEquip.Interval or 10) then
                PetEquip.EquipNow()
            end
        end
        task.wait(1)
    end
end)
end)

-- ------------------------------------------------------------------------
-- Auto Skill Tree (Gem で Skill Tree のノードを解放する)
--   ゲームのルール (SkillTreeController / SkillTreeFormula と同じ):
--     ・送るもの: SkillTreeService.RF.Unlock({ Name = ノード名 })
--     ・親ノードが解放済み (または木の根元) でないと解放できない
--     ・Clicking / Pets / Eggs の木の中は、入口のノード (0 Gem) を先に解放する
--     ・RequiredIsland の島が解放済みであること
--     ・値段はノードごとに固定 (SkillTreeFormula.GetPrice)
-- ------------------------------------------------------------------------
run(function()
-- 効果の種類 → 画面に出すグループ名
local TYPE_GROUP = {
    TapPower = "Click Power",
    CriticalTapChance = "Criticals", CriticalTapDamage = "Criticals",
    AutoClickSpeed = "Auto Clicker", AutoClickPower = "Auto Clicker", AutoClickCritical = "Auto Clicker",
    PetPower = "Pet Power",
    PetXPGain = "Pet XP",
    EnchantLuck = "Enchant Luck",
    EggLuck = "Egg Luck", MythicLuck = "Egg Luck",
    GoldenChance = "Golden / Rainbow", RainbowChance = "Golden / Rainbow", DiamondChance = "Golden / Rainbow",
    HatchSpeed = "Hatch Speed",
    RebirthGems = "Rebirth Gems",
    SecretLuck = "Egg Luck",
    CraftShinyChance = "Golden / Rainbow",
    OfflineHatchHours = "Offline Hatch",
    FishingLuck = "Fishing", FishingCatchSpeed = "Fishing", FishingBaitSaver = "Fishing", FishingVariantLuck = "Fishing",
}
-- おすすめ順 (上ほど先に買う)
local GROUP_RANK = {
    ["Features"] = 1, ["Click Power"] = 2, ["Pet Power"] = 3, ["Egg Luck"] = 4, ["Hatch Speed"] = 5,
    ["Auto Clicker"] = 6, ["Criticals"] = 7, ["Golden / Rainbow"] = 8, ["Rebirth Gems"] = 9,
    ["Enchant Luck"] = 10, ["Pet XP"] = 11, ["Fishing"] = 12, ["Offline Hatch"] = 13,
}
local TREE_LABEL = { Origin = "Main", Clicking = "Clicking", Pets = "Pets", Eggs = "Eggs", Fishing = "Fishing", TimeRift = "Time Rift" }
local rootTree = { Origin = true } -- 世界ごとの一番上の木 (入口のノードが無い)

local nodes = nil      -- [名前] = { Data, Tree, Parent }  (SkillTreeFormula.Nodes)
local categoryOf = {}  -- [木の名前] = その木の入口ノードの名前
local skillCount = 0

local function loadNodes()
    if nodes then return true end
    local formula = Mod.SkillTreeFormula
    if type(formula) ~= "table" or type(formula.Nodes) ~= "table" then return false end
    nodes = formula.Nodes
    for _, t in pairs(type(formula.RootTrees) == "table" and formula.RootTrees or {}) do rootTree[t] = true end
    skillCount = 0
    for name, entry in pairs(nodes) do
        local d = entry.Data
        if d.Category and d.Tree then categoryOf[d.Tree] = name end
        if not d.Category and not d.Origin then skillCount = skillCount + 1 end
    end
    return true
end

local function groupOf(d)
    if d.Category or d.Origin then return "Path" end
    if d.Type then return TYPE_GROUP[d.Type] or "Other" end
    return "Features" -- Auto Clicker / Auto Rebirth / Pet Teams などの機能の解放
end

-- ゲームパスなどで 0 Gem になるノードだけ、ゲームの計算 (GetPrice) を使う
local SPECIAL_PRICE = { ["Auto Clicker"] = true, ["Auto Rebirth"] = true, ["Pet Teams"] = true }
local function priceOf(data, name, d)
    local formula = Mod.SkillTreeFormula
    if SPECIAL_PRICE[name] and formula and formula.GetPrice then
        local p = isolated(formula.GetPrice, data, name)
        if type(p) == "number" and p < math.huge then return p end
    end
    return math.max(0, math.ceil(tonumber(d.Cost) or 0))
end

-- そのノードを買う通貨 (World 1 = Gems / Time Rift の木 = RiftGems)
local function currencyOf(name)
    local formula = Mod.SkillTreeFormula
    if formula and formula.GetCurrency then
        local ok, key = pcall(formula.GetCurrency, name)
        if ok and type(key) == "string" then return key end
    end
    return "Gems"
end

-- 今の自分のデータ
local function snapshot()
    local data = getPlayerData()
    if not data then return nil end
    local st = type(data.SkillTree) == "table" and data.SkillTree or {}
    return {
        data = data,
        unlocked = type(st.Unlocked) == "table" and st.Unlocked or {},
        visited = type(st.VisitedRebirthShops) == "table" and st.VisitedRebirthShops or {},
        islands = (type(data.Progression) == "table" and type(data.Progression.UnlockedIslands) == "table") and data.Progression.UnlockedIslands or {},
        gems = World.Read(data.Currencies, "Gems"),
        wallet = { Gems = World.Read(data.Currencies, "Gems"), RiftGems = World.Read(data.Currencies, "RiftGems") },
        local_ = {}, -- 送ってすぐの「解放したつもり」(データの更新を待たずに次を計算するため)
    }
end

local function isOwned(ctx, name)
    return ctx.unlocked[name] == true or ctx.local_[name] == true
end

-- 今すぐ解放できない理由 (解放できるなら nil)
local function blockedReason(ctx, name, entry)
    local d = entry.Data
    if d.Origin then return "root" end
    if isOwned(ctx, name) then return "owned" end
    if not rootTree[entry.Tree] and not isOwned(ctx, categoryOf[entry.Tree] or "") then
        return "tree " .. tostring(TREE_LABEL[entry.Tree] or entry.Tree) .. " locked"
    end
    local parent = entry.Parent and nodes[entry.Parent]
    if parent and not parent.Data.Origin and not isOwned(ctx, entry.Parent) then
        return "needs " .. tostring(entry.Parent)
    end
    if type(d.RequiredIsland) == "string" and d.RequiredIsland ~= "" and ctx.islands[d.RequiredIsland] ~= true then
        return "island: " .. d.RequiredIsland
    end
    if type(d.RequiredRebirthShop) == "string" and d.RequiredRebirthShop ~= "" and ctx.visited[d.RequiredRebirthShop] ~= true then
        return "visit " .. d.RequiredRebirthShop .. " shop"
    end
    if (Skill.Failed[name] or 0) > os.clock() then
        return "retry later"
    end
    -- ゲームが隠しているノード (島を解放するまで見えない物 / まだ出していない Auto Rebirth)
    local formula = Mod.SkillTreeFormula
    if formula and formula.IsWithheld and (d.HideUntilIsland == true or name == formula.AutoRebirthNode) then
        if isolated(formula.IsWithheld, ctx.data, name) == true then return "hidden" end
    end
    return nil
end

local function isWanted(name, entry)
    if not Skill.Trees[TREE_LABEL[entry.Tree] or entry.Tree] then return false end
    local g = groupOf(entry.Data)
    if g == "Path" then return false end
    return Skill.Groups[g] ~= false
end

-- 買う候補を作る (欲しいノード + そこまでの通り道)
local function plan(ctx)
    local need = {}   -- [名前] = 順位 (小さいほど先)
    local function mark(name, rank)
        if not name or isOwned(ctx, name) then return end
        local entry = nodes[name]
        if not entry or entry.Data.Origin then return end
        if need[name] and need[name] <= rank then return end
        need[name] = rank
        if Skill.BuyPaths then
            if entry.Parent then mark(entry.Parent, rank) end
            if not rootTree[entry.Tree] then mark(categoryOf[entry.Tree], rank) end
        end
    end
    for name, entry in pairs(nodes) do
        if not isOwned(ctx, name) and isWanted(name, entry) then
            mark(name, GROUP_RANK[groupOf(entry.Data)] or 20)
        end
    end

    local list = {}
    for name, rank in pairs(need) do
        local entry = nodes[name]
        local d = entry.Data
        table.insert(list, {
            Name = name,
            Display = d.DisplayName or name,
            Price = priceOf(ctx.data, name, d),
            Currency = currencyOf(name),
            Rank = rank,
            Group = groupOf(d),
            Tree = TREE_LABEL[entry.Tree] or entry.Tree,
            Blocked = blockedReason(ctx, name, entry),
        })
    end
    table.sort(list, function(a, b)
        if (a.Blocked == nil) ~= (b.Blocked == nil) then return a.Blocked == nil end
        if Skill.Order == "Recommended" and a.Rank ~= b.Rank then return a.Rank < b.Rank end
        if a.Price ~= b.Price then return a.Price < b.Price end
        return a.Name < b.Name
    end)
    return list
end

local function budget(ctx, item)
    local cur = item and item.Currency or "Gems"
    if ctx.wallet[cur] == nil and ctx.data then ctx.wallet[cur] = World.Read(ctx.data.Currencies, cur) end
    return math.max(0, (ctx.wallet[cur] or 0) - (Skill.Reserve or 0))
end

local function affordable(ctx, item)
    if item.Blocked then return false end
    if (Skill.MaxPrice or 0) > 0 and item.Price > Skill.MaxPrice then return false end
    return item.Price <= budget(ctx, item)
end

-- 画面に出す情報 (買わずに計算だけ)
Skill.Describe = function()
    if not loadNodes() then
        return { ok = false, reason = L("Skill Tree のデータを読めませんでした") }
    end
    local ctx = snapshot()
    if not ctx then return { ok = false, reason = L("プレイヤーデータを読み込み中...") } end
    local owned = 0
    for name, entry in pairs(nodes) do
        if not entry.Data.Category and not entry.Data.Origin and isOwned(ctx, name) then owned = owned + 1 end
    end
    local list = plan(ctx)
    local nextItem, nextBuyable = list[1], nil
    for _, item in ipairs(list) do
        if affordable(ctx, item) then nextBuyable = item break end
    end
    return {
        ok = true, gems = ctx.gems, riftGems = ctx.wallet.RiftGems, budget = budget(ctx, nextItem), owned = owned, total = skillCount,
        list = list, nextItem = nextItem, nextBuyable = nextBuyable,
    }
end

-- 1 回分の購入 (買えるものを最大 maxBuys 個)。戻り値: 買った数, 買った名前の一覧
Skill.BuyPass = function(maxBuys)
    if not loadNodes() then
        Skill.Status = L("Skill Tree のデータを読めませんでした")
        return 0, {}
    end
    if not Skill.UnlockRemote then
        Skill.Status = L("SkillTreeService が見つかりません")
        return 0, {}
    end
    local ctx = snapshot()
    if not ctx then
        Skill.Status = L("プレイヤーデータを読み込み中...")
        return 0, {}
    end

    local bought, names = 0, {}
    for _ = 1, (maxBuys or 10) do
        if not scriptRunning then break end
        local list = plan(ctx)
        local target = nil
        for _, item in ipairs(list) do
            if affordable(ctx, item) then target = item break end
        end
        if not target then
            local first = list[1]
            if not first then
                Skill.Status = L("選んだ条件のノードは全部解放済み")
            elseif first.Blocked then
                Skill.Status = string.format(L("次: %s (%s)"), first.Display, first.Blocked)
            elseif (Skill.MaxPrice or 0) > 0 and first.Price > Skill.MaxPrice then
                Skill.Status = string.format(L("次: %s は上限価格 (%s) より高い"), first.Display, formatNumber(Skill.MaxPrice))
            else
                Skill.Status = string.format(L("次: %s まであと %s %s"), first.Display, formatNumber(first.Price - budget(ctx, first)),
                    first.Currency == "RiftGems" and "rift gems" or "gems")
            end
            break
        end

        local res = isolated(Skill.UnlockRemote.InvokeServer, Skill.UnlockRemote, { Name = target.Name })
        if type(res) == "table" and res.Success == true then
            bought = bought + 1
            Skill.Bought = Skill.Bought + 1
            Skill.LastBought = target.Display
            ctx.local_[target.Name] = true
            ctx.wallet[target.Currency or "Gems"] = (ctx.wallet[target.Currency or "Gems"] or 0) - target.Price
            table.insert(names, target.Display)
            Skill.Status = string.format(L("解放: %s (%s gems)"), target.Display, formatNumber(target.Price))
            task.wait(0.3) -- サーバーの送信制限 (RateLimited) に当たらないように
        else
            local reason = type(res) == "table" and tostring(res.Reason) or "no response"
            if reason == "AlreadyUnlocked" then
                ctx.local_[target.Name] = true
            elseif reason == "RateLimited" or reason == "Locked" or reason == "NotReady" then
                Skill.Status = L("サーバーが混んでいるので少し待ちます (") .. reason .. ")"
                task.wait(1)
                break
            elseif reason == "InsufficientGems" then
                Skill.Status = string.format(L("Gem が足りません (%s)"), target.Display)
                break
            else
                -- 解放できなかったノードは 30 秒は飛ばす (同じ失敗を繰り返さない)
                Skill.Failed[target.Name] = os.clock() + 30
                Skill.Status = string.format(L("%s を解放できませんでした (%s)"), target.Display, reason)
            end
        end
    end
    return bought, names
end

task.spawn(function()
    while scriptRunning do
        if Skill.Enabled then
            local ok, bought, names = pcall(Skill.BuyPass, 10)
            if ok and bought > 0 and Skill.NotifyOnBuy then
                notify({
                    Title = "Skill Tree",
                    Content = string.format(L("解放: %s"), table.concat(names, ", ")),
                    Type = "Success",
                    Duration = 3,
                })
            elseif not ok then
                Skill.Status = L("エラー: ") .. tostring(bought)
            end
        end
        task.wait(Skill.Interval or 2)
    end
end)
end)

-- ------------------------------------------------------------------------
-- Auto Tap Chest / Auto Shrine
--   Tap Chest (TapChestController / TapChestConfig と同じ):
--     ・Sky Island と Desert に 1 つずつ。6 時間ごとに受け取れる (data.TapChests[Id] = 次に受け取れる時刻)
--     ・TapChestService.RF.Claim(Id) を、チェストの近く (45 studs 以内) で送る
--   Shrine (ShrineController / ShrineConfig と同じ):
--     ・Autumn 島の Shrine で Luck / Golden / AutoClicker の加護を 1 つ選ぶ
--     ・ShrineService.RF.Choose(Key) を、Shrine の近く (45 studs 以内) で送る
--     ・今の加護はプレイヤーの属性 ShrineBlessing / ShrineTier。切り替えると Tier が I に戻る
--     ・サーバーを出ると 10 分で消えるので、入り直したら選び直す
--   どちらも遠くまで移動するので、その間は Travel.Busy を立てて他の自動機能の移動を止める
-- ------------------------------------------------------------------------
run(function()
local FALLBACK_CHESTS = {
    SkyIsland = { Id = "SkyIsland", Island = "Sky Island", Cooldown = 21600 },
    Desert = { Id = "Desert", Island = "Desert", Cooldown = 21600 },
}
local CHEST_ORDER = { "SkyIsland", "Desert" }

local function chestConfig(id)
    local cfg = Mod.TapChestConfig
    if type(cfg) == "table" and type(cfg.Chests) == "table" and cfg.Chests[id] then
        return cfg.Chests[id]
    end
    return FALLBACK_CHESTS[id]
end

local function islandUnlocked(data, island)
    local prog = data and data.Progression
    return type(prog) == "table" and type(prog.UnlockedIslands) == "table" and prog.UnlockedIslands[island] == true
end

local function hrpOrNil()
    local hrp = getHRP()
    return hrp
end

-- 遠くへ移動する (周りが読み込まれていなければ読み込みを頼む)
local function moveTo(cf)
    local char = LocalPlayer.Character
    local hrp = getHRP()
    if not char or not hrp then return false end
    if currentTween then
        pcall(function() currentTween:Cancel() end)
        currentTween = nil
    end
    pcall(function() LocalPlayer:RequestStreamAroundAsync(cf.Position, 3) end)
    char:PivotTo(cf)
    hrp.AssemblyLinearVelocity = Vector3.zero
    hrp.AssemblyAngularVelocity = Vector3.zero
    restoreCharacterCollisions()
    return true
end

-- 移動して何かをして、(設定なら) 元の場所へ戻る。その間は他の機能の移動を止める
local function trip(goBack, fn)
    local hrp = hrpOrNil()
    if not hrp then return false, "no character" end
    if Travel.Busy then return false, "busy" end
    local back = hrp.CFrame
    Travel.Busy = true
    local ok, a, b = pcall(fn)
    if goBack then
        task.wait(0.2)
        moveTo(back)
    end
    Travel.Busy = false
    if not ok then return false, tostring(a) end
    return a, b
end

-- ---- Tap Chest ---------------------------------------------------------
local function findChestModel(id)
    for _, m in ipairs(CollectionService:GetTagged("TapChest")) do
        if m:GetAttribute("TapChestId") == id then return m end
    end
    return nil
end

-- チェストの正面 (受け取りのボタンが出る所) に立つ位置
local function chestStandCFrame(model)
    local front = model:GetAttribute("TapChestFront")
    local size = model:GetAttribute("TapChestSize")
    if typeof(front) ~= "CFrame" or typeof(size) ~= "Vector3" then
        local cf, sz = model:GetBoundingBox()
        front, size = cf, sz
    end
    local bottom = front.Position - Vector3.new(0, size.Y * 0.5, 0)
    local stand = bottom + front.LookVector * (size.Z * 0.5 + 4) + Vector3.new(0, 3, 0)
    return CFrame.lookAt(stand, Vector3.new(front.Position.X, stand.Y, front.Position.Z))
end

-- 状態: "locked" / "ready" / 残り秒数
local function chestState(data, id)
    local cfg = chestConfig(id)
    if not cfg then return "unknown" end
    if not islandUnlocked(data, cfg.Island) then return "locked" end
    local readyAt = data and type(data.TapChests) == "table" and tonumber(data.TapChests[id]) or 0
    local left = readyAt - Workspace:GetServerTimeNow()
    if left <= 0 then return "ready" end
    return left
end

Claims.ChestText = function()
    local data = getPlayerData()
    local parts = {}
    for _, id in ipairs(CHEST_ORDER) do
        local cfg = chestConfig(id)
        local st = chestState(data, id)
        local label
        if st == "locked" then
            label = L("島が未解放")
        elseif st == "ready" then
            label = L("受け取れる")
        elseif type(st) == "number" then
            local s = math.floor(st)
            label = string.format(L("あと %d:%02d:%02d"), math.floor(s / 3600), math.floor(s % 3600 / 60), s % 60)
        else
            label = "?"
        end
        table.insert(parts, string.format("%s: %s", cfg and cfg.Island or id, label))
    end
    return table.concat(parts, "\n")
end

-- 1 つのチェストを受け取る。戻り値: 成功したか, コイン or 理由
Claims.ClaimChest = function(id, goBack)
    if not Claims.ChestRemote then return false, L("TapChestService が見つかりません") end
    local data = getPlayerData()
    local st = chestState(data, id)
    if st == "locked" then return false, L("島が未解放") end
    if st ~= "ready" then return false, L("まだ受け取れません") end
    local cfg = chestConfig(id)

    return trip(goBack, function()
        local model = findChestModel(id)
        if not model then
            -- まだ読み込まれていなければ、その島へ行って出てくるのを待つ
            local landing = IslandLandingPositions[cfg.Island]
            if not landing then return false, L("チェストの場所が分かりません") end
            moveTo(CFrame.new(landing + Vector3.new(0, 5, 0)))
            local deadline = os.clock() + 4
            repeat
                task.wait(0.2)
                model = findChestModel(id)
            until model or os.clock() > deadline
        end
        if not model then return false, L("チェストが見つかりません") end
        moveTo(chestStandCFrame(model))
        task.wait(0.5)
        local res = isolated(Claims.ChestRemote.InvokeServer, Claims.ChestRemote, id)
        if type(res) == "table" and res.Success == true then
            Claims.ChestCount = Claims.ChestCount + 1
            Claims.ChestCoins = Claims.ChestCoins + (tonumber(res.Coins) or 0)
            return true, tonumber(res.Coins) or 0
        end
        return false, type(res) == "table" and tostring(res.Reason or "failed") or L("応答がありません")
    end)
end

-- 受け取れるチェストを全部受け取る。戻り値: 受け取った数
Claims.ClaimAllChests = function(goBack, manual)
    local got = 0
    for _, id in ipairs(CHEST_ORDER) do
        local cfg = chestConfig(id)
        local data = getPlayerData()
        if chestState(data, id) == "ready" then
            Claims.ChestStatus = string.format(L("%s のチェストを受け取り中..."), cfg.Island)
            local ok, info = Claims.ClaimChest(id, goBack)
            if ok then
                got = got + 1
                Claims.ChestStatus = string.format(L("%s: %s coins 受け取り"), cfg.Island, formatNumber(info))
                if Claims.NotifyChest then
                    notify({ Title = "Tap Chest", Content = string.format("%s: +%s coins", cfg.Island, formatNumber(info)), Type = "Success", Duration = 3 })
                end
            else
                Claims.ChestStatus = string.format("%s: %s", cfg.Island, tostring(info))
                Claims.ChestRetryAt[id] = os.clock() + 60
            end
            task.wait(0.5)
        end
    end
    if manual and got == 0 then
        notify({ Title = "Tap Chest", Content = L("今受け取れるチェストはありません"), Type = "Info", Duration = 2.5 })
    end
    return got
end

task.spawn(function()
    while scriptRunning do
        if Claims.ChestEnabled and World.Blocked("Main") then Claims.ChestStatus = World.BlockText("Main") elseif Claims.ChestEnabled and not Travel.Busy and not Defense.Active then
            local data = getPlayerData()
            for _, id in ipairs(CHEST_ORDER) do
                if Claims.ChestEnabled and chestState(data, id) == "ready" and (Claims.ChestRetryAt[id] or 0) <= os.clock() then
                    local cfg = chestConfig(id)
                    Claims.ChestStatus = string.format(L("%s のチェストを受け取り中..."), cfg.Island)
                    local ok, info = Claims.ClaimChest(id, Claims.ChestReturn)
                    if ok then
                        Claims.ChestStatus = string.format(L("%s: %s coins 受け取り"), cfg.Island, formatNumber(info))
                        if Claims.NotifyChest then
                            notify({ Title = "Tap Chest", Content = string.format("%s: +%s coins", cfg.Island, formatNumber(info)), Type = "Success", Duration = 3 })
                        end
                    elseif info ~= "busy" then
                        Claims.ChestStatus = string.format(L("%s: %s (1 分後にもう一度)"), cfg.Island, tostring(info))
                        Claims.ChestRetryAt[id] = os.clock() + 60
                    end
                    task.wait(1)
                end
            end
        end
        task.wait(5)
    end
end)

-- ---- Shrine ------------------------------------------------------------
local BLESSING_NAMES = { Luck = "Luck", Golden = "Golden Chance", AutoClicker = "Auto Clicker" }
local TIER_NAMES = { "I", "II", "III" }

local function findShrine()
    local islands = Workspace:FindFirstChild("Ts2Islands")
    local autumn = islands and islands:FindFirstChild("Autumn")
    local shrine = autumn and autumn:FindFirstChild("Shrine")
    if shrine and shrine:IsA("Model") then return shrine end
    return nil
end

local function shrineStandCFrame(model)
    local cf, size = model:GetBoundingBox()
    local bottom = cf.Position - Vector3.new(0, size.Y * 0.5, 0)
    local stand = bottom + cf.LookVector * (math.max(size.X, size.Z) * 0.5 + 6) + Vector3.new(0, 3, 0)
    return CFrame.lookAt(stand, Vector3.new(cf.Position.X, stand.Y, cf.Position.Z))
end

Claims.CurrentBlessing = function()
    local key = LocalPlayer:GetAttribute("ShrineBlessing")
    if type(key) ~= "string" or BLESSING_NAMES[key] == nil then return nil, 0 end
    local tier = math.clamp(math.floor(tonumber(LocalPlayer:GetAttribute("ShrineTier")) or 1), 1, 3)
    return key, tier
end

Claims.ShrineText = function()
    local key, tier = Claims.CurrentBlessing()
    if not key then return L("今の加護: なし") end
    return string.format(L("今の加護: %s (Tier %s)"), BLESSING_NAMES[key], TIER_NAMES[tier] or tostring(tier))
end

-- 選んだ加護にする。戻り値: 成功したか, 理由
Claims.ChooseBlessing = function(key, goBack)
    if not Claims.ShrineRemote then return false, L("ShrineService が見つかりません") end
    if not BLESSING_NAMES[key] then return false, L("加護の種類が不正です") end
    local data = getPlayerData()
    if not islandUnlocked(data, "Autumn") then return false, L("Autumn 島が未解放") end

    return trip(goBack, function()
        local shrine = findShrine()
        if not shrine then
            moveTo(CFrame.new(IslandLandingPositions["Autumn"] + Vector3.new(0, 5, 0)))
            local deadline = os.clock() + 4
            repeat
                task.wait(0.2)
                shrine = findShrine()
            until shrine or os.clock() > deadline
        end
        if not shrine then return false, L("Shrine が見つかりません") end
        moveTo(shrineStandCFrame(shrine))
        task.wait(0.5)
        local res = isolated(Claims.ShrineRemote.InvokeServer, Claims.ShrineRemote, key)
        if type(res) == "table" and res.Success == true then
            return true, nil
        end
        if res == true then return true, nil end
        return false, type(res) == "table" and tostring(res.Reason or "failed") or L("応答がありません")
    end)
end

task.spawn(function()
    local retryAt = 0
    while scriptRunning do
        if Claims.ShrineEnabled and World.Blocked("Main") then Claims.ShrineStatus = World.BlockText("Main") elseif Claims.ShrineEnabled and not Travel.Busy and not Defense.Active and os.clock() >= retryAt then
            local current = Claims.CurrentBlessing()
            local want = Claims.ShrineChoice
            -- 加護が無い時は選ぶ。違う加護の時は「切り替える」が ON の時だけ (Tier が戻るため)
            if current == nil or (Claims.ShrineSwitch and current ~= want) then
                Claims.ShrineStatus = string.format(L("%s を選びに Shrine へ移動中..."), BLESSING_NAMES[want] or want)
                local ok, reason = Claims.ChooseBlessing(want, Claims.ShrineReturn)
                if ok then
                    Claims.ShrineStatus = string.format(L("%s の加護を選びました"), BLESSING_NAMES[want] or want)
                    notify({ Title = "Shrine", Content = string.format(L("%s の加護を選びました"), BLESSING_NAMES[want] or want), Type = "Success", Duration = 3 })
                    retryAt = os.clock() + 10
                elseif reason ~= "busy" then
                    Claims.ShrineStatus = string.format(L("選べませんでした: %s (30 秒後にもう一度)"), tostring(reason))
                    retryAt = os.clock() + 30
                end
            else
                Claims.ShrineStatus = current == want and L("選んだ加護が付いています") or L("別の加護が付いています (切り替え OFF)")
            end
        end
        task.wait(3)
    end
end)
end)

-- ------------------------------------------------------------------------
-- Auto Pet Defense (ColosseumService のウェーブ防衛)
--   ゲームのルール (ColosseumController / WaveDefenseConfig / ColosseumRelicConfig):
--     ・StartWaveDefense で開始 → 敵は WaveDefenseOpponentSpawned で 1 体ずつ届く (Id / Health / ArrivalTime / Golden)
--     ・AttackOpponent(Id) で攻撃。サーバーの間隔は 0.2s (猶予 0.08s)。ゲーム本体は 0.14s ごと
--     ・1.2s 以内に攻撃を続けるとコンボで最大 +50%
--     ・CriticalAttackOpponent(Id) は 10 倍ダメージ + 2 秒押し戻し (4 秒に 1 回)
--     ・敵を倒すと Drop (Treat / Freeze / Rush / Bomb / Heart) → CollectDrop(DropId) で拾う
--     ・敵が端まで着くとハートが減る。0 で終了 (WaveDefenseGameOver) → ReturnFromArena で戻る
--     ・終わると Relic の報酬 → ClaimMinigameReward("keep" / "replace")
-- ------------------------------------------------------------------------
run(function()
local CLICK_COOLDOWN, CLICK_GRACE, CRIT_COOLDOWN = 0.2, 0.08, 4
local RELIC_TIER = { BronzeRing = 1, SilverRing = 2, GoldRing = 3, PlatinumRing = 4, DiamondRing = 5 }
-- それぞれの効果の最大値 (Diamond Ring の上限) で割って、効果をまとめて比べる
local BOOST_MAX = { Walkspeed = 0.15, ClickMultiplier = 0.25, CriticalChance = 0.05, HatchSpeed = 0.18, RebirthMultiplier = 0.05, SecretLuck = 0.03 }

local enemies = {}     -- [Id] = { health, maxHealth, arrival, golden, boss, pending }
local drops = {}       -- [DropId] = true (拾っている途中)
local lastCrit = 0
local lastHitDamage = 0
local inflight = 0

local function now() return Workspace:GetServerTimeNow() end

local function resetRun()
    table.clear(enemies)
    table.clear(drops)
    Defense.Hearts = 0
    Defense.Wave = 0
end

local function call(name, ...)
    local remote = Defense.Remotes[name]
    if not remote then return nil end
    return isolated(remote.InvokeServer, remote, ...)
end

-- ---- 落ちた物を拾う -------------------------------------------------------
local function collectDrop(drop)
    if not Defense.CollectDrops or type(drop) ~= "table" or drop.Id == nil or drops[drop.Id] then return end
    drops[drop.Id] = true
    task.delay(0.35, function()
        local res = call("CollectDrop", drop.Id)
        drops[drop.Id] = nil
        if type(res) ~= "table" then return end
        Defense.Drops = Defense.Drops + 1
        if res.Kind == "Heart" and res.Hearts then Defense.Hearts = res.Hearts end
        if res.Kind == "Freeze" then
            -- 凍っている間は敵が止まるので、着く時刻を後ろへずらす
            local shift = tonumber(res.Shift) or 3
            for _, e in pairs(enemies) do e.arrival = e.arrival + shift end
        elseif res.Kind == "Bomb" and type(res.Hits) == "table" then
            for _, h in ipairs(res.Hits) do
                if h.Defeated then enemies[h.Id] = nil elseif enemies[h.Id] then enemies[h.Id].health = h.Health end
            end
        end
    end)
end

local function defeated(id, drop)
    if enemies[id] then
        enemies[id] = nil
        Defense.Kills = Defense.Kills + 1
    end
    collectDrop(drop)
end

-- ---- サーバーからの知らせ (ゲーム本体と同じ RemoteEvent を聞く) -------------------
local function bind(name, fn)
    local ev = Defense.Events[name]
    if ev then
        track(ev.OnClientEvent:Connect(function(...)
            Defense.LastEventAt = os.clock()
            pcall(fn, ...)
        end))
    end
end

bind("WaveDefenseOpponentSpawned", function(p)
    if type(p) ~= "table" or p.Id == nil then return end
    Defense.Active = true
    enemies[p.Id] = {
        health = tonumber(p.Health) or tonumber(p.MaxHealth) or 1,
        maxHealth = tonumber(p.MaxHealth) or 1,
        arrival = tonumber(p.ArrivalTime) or (now() + 8),
        golden = p.Golden == true,
        boss = p.Tier == "Boss",
        pending = 0,
    }
end)
bind("WaveDefenseOpponentDefeated", function(p)
    if type(p) == "table" and p.OpponentId ~= nil then defeated(p.OpponentId, p.Drop) end
end)
bind("WaveDefensePetShot", function(p)
    if type(p) ~= "table" or p.Id == nil then return end
    if p.Defeated then defeated(p.Id, p.Drop)
    elseif enemies[p.Id] and p.Health then enemies[p.Id].health = p.Health end
end)
bind("WaveDefenseHeartLost", function(p)
    if type(p) ~= "table" then return end
    if p.OpponentId ~= nil then enemies[p.OpponentId] = nil end
    if not p.Fled and p.Hearts then Defense.Hearts = p.Hearts end
end)
bind("WaveDefenseWaveStarting", function(p)
    Defense.Active = true
    if type(p) == "table" and p.Wave then Defense.Wave = p.Wave end
end)
bind("WaveDefenseWaveComplete", function(p)
    if type(p) == "table" and p.WaveCompleted then
        Defense.Wave = p.WaveCompleted
        Defense.BestThisSession = math.max(Defense.BestThisSession, p.WaveCompleted)
    end
end)
-- ゲーム本体の Wave 表示を片付ける。
-- 本体は「自分で始めた回」だけ終わりに消す (WaveStarting では誰が始めても表示するのに、
-- WaveComplete / GameOver は本体が始めた時しか消さない) ので、スクリプトから始めた回は残ってしまう
Defense.CleanupUi = function()
    onUi(function()
        if Defense.Active then return end
        local gui = LocalPlayer:FindFirstChildOfClass("PlayerGui")
        local hud = gui and gui:FindFirstChild("WaveDefense")
        if hud and hud:IsA("ScreenGui") then
            hud.Enabled = false
            local waveHud = hud:FindFirstChild("WaveHUD")
            if waveHud and waveHud:IsA("GuiObject") then waveHud.Visible = false end
        end
        local msg = gui and gui:FindFirstChild("WaveStartMessage")
        if msg and msg:IsA("ScreenGui") then msg.Enabled = false end
        local gameFolder = Workspace:FindFirstChild("Game")
        local arena = gameFolder and gameFolder:FindFirstChild("WaveDefense")
        local board = arena and arena:FindFirstChild("Board")
        local surface = board and board:FindFirstChild("SurfaceGUI")
        if surface and surface:IsA("SurfaceGui") then surface.Enabled = false end
        -- 本体が「遊んでいる」と思い込んだままだと次に入口へ入っても始まらない
        if LocalPlayer:GetAttribute("ColosseumActive") then LocalPlayer:SetAttribute("ColosseumActive", nil) end
    end)
end

bind("WaveDefenseGameOver", function(p)
    -- 本体が自分の終わりの演出 (約 2.5 秒) をしてから片付ける
    task.delay(4, Defense.CleanupUi)
    Defense.Active = false
    Defense.LastResult = type(p) == "table" and (tonumber(p.WavesCompleted) or 0) or 0
    Defense.Runs = Defense.Runs + 1
    Defense.BestThisSession = math.max(Defense.BestThisSession, Defense.LastResult)
    if Webhook and Webhook.Feature then
        local left = type(p) == "table" and p.Left == true
        Webhook:Feature("Defense", {
            title = left and "🛡️ Pet Defense (left)" or "🛡️ Pet Defense finished",
            description = string.format(L("**Wave %d** まで  ·  このセッション %d 回  ·  最高 Wave %d"),
                Defense.LastResult, Defense.Runs, Defense.BestThisSession),
            color = 0x30D158,
        })
    end
    resetRun()
    Defense.GameOverAt = os.clock()
end)

-- ---- 狙う敵 --------------------------------------------------------------
-- 普通の敵: 端に着くのが一番早いもの。Golden: 急ぎの敵がいない時だけ (逃げる前に倒すと Treat)
local function pickTarget()
    local t = now()
    local urgent, urgentArrival, golden = nil, math.huge, nil
    for id, e in pairs(enemies) do
        if e.health - e.pending > 0 then
            if e.golden then
                if not golden or e.arrival < enemies[golden].arrival then golden = id end
            elseif e.arrival < urgentArrival then
                urgent, urgentArrival = id, e.arrival
            end
        end
    end
    if golden and Defense.HuntGolden and (not urgent or urgentArrival - t > 3) then
        return golden
    end
    return urgent or golden
end

-- クリティカル: ボス → 一番急ぎで体力が多い敵 (ほぼ倒れている敵には使わない)
local function pickCritTarget()
    local best, bestScore = nil, -math.huge
    local t = now()
    for id, e in pairs(enemies) do
        local left = e.health - e.pending
        if left > math.max(lastHitDamage * 3, 0) and not e.golden then
            local score = (e.boss and 1e6 or 0) - (e.arrival - t) * 100 + left / math.max(e.maxHealth, 1)
            if score > bestScore then best, bestScore = id, score end
        end
    end
    return best
end

local function applyResult(id, res, est, crit)
    local e = enemies[id]
    if e then e.pending = math.max(0, e.pending - est) end
    if type(res) ~= "table" then return end
    if res.Defeated then
        defeated(id, res.Drop)
        return
    end
    if e and res.Health then
        local dealt = e.health - res.Health
        if dealt > 0 then lastHitDamage = crit and math.max(lastHitDamage, dealt / 10) or dealt end
        e.health = res.Health
        if res.MaxHealth then e.maxHealth = res.MaxHealth end
        if crit then e.arrival = tonumber(res.NewArrivalTime) or (e.arrival + 2) end
    end
end

-- 返事を待たずに一定間隔で送る (ping が高くても攻撃の回数が落ちない)
local function fire(name, id, crit)
    local e = enemies[id]
    local est = crit and lastHitDamage * 10 or lastHitDamage
    if e then e.pending = e.pending + est end
    inflight = inflight + 1
    task.spawn(function()
        local res = call(name, id)
        inflight = inflight - 1
        applyResult(id, res, est, crit)
    end)
end

-- 攻撃のループ (自分で始めた時も、手で始めた時も、敵がいれば攻撃する)
task.spawn(function()
    local lastAttack = 0
    while scriptRunning do
        -- 終わりの知らせを取りこぼした時のため: 30 秒なにも届かなければ終わったことにする
        if Defense.Active and os.clock() - (Defense.LastEventAt or 0) > 30 then
            Defense.Active = false
            resetRun()
            Defense.CleanupUi()
        end
        if Defense.AutoAttack and next(enemies) ~= nil then
            local t = os.clock()
            local interval = math.max(CLICK_COOLDOWN - CLICK_GRACE + 0.005, Defense.AttackInterval or 0.14)
            if t - lastAttack >= interval and inflight < 6 then
                lastAttack = t
                if Defense.AutoCrit and t - lastCrit >= CRIT_COOLDOWN + 0.05 then
                    local critId = pickCritTarget()
                    if critId then
                        lastCrit = t
                        fire("CriticalAttackOpponent", critId, true)
                    end
                end
                local id = pickTarget()
                if id then fire("AttackOpponent", id, false) end
            end
            task.wait()
        else
            task.wait(0.1)
        end
    end
end)

-- ---- Relic の選び方 ------------------------------------------------------
local function boostValue(relic, kind)
    if type(relic) ~= "table" or type(relic.Boosts) ~= "table" then return 0 end
    for _, b in ipairs(relic.Boosts) do
        if b.Type == kind then return tonumber(b.Value) or 0 end
    end
    return 0
end

local function relicScore(relic)
    if type(relic) ~= "table" then return -1 end
    local total = 0
    for _, b in ipairs(relic.Boosts or {}) do
        total = total + (tonumber(b.Value) or 0) / (BOOST_MAX[b.Type] or 1)
    end
    return (RELIC_TIER[relic.Name] or 0) * 10 + total
end

-- 戻り値: "replace" / "keep" / nil (手で選ぶ)
local function decideRelic(pending, current)
    local mode = Defense.RelicMode
    if mode == "Manual" then return nil end
    if current == nil then return "replace" end
    if mode == "Always Keep" then return "keep" end
    if mode == "Always New" then return "replace" end
    local new = pending.NewRelic
    local stat = ({ ["Click Multiplier"] = "ClickMultiplier", ["Hatch Speed"] = "HatchSpeed", ["Secret Luck"] = "SecretLuck" })[mode]
    if stat then
        local a, b = boostValue(new, stat), boostValue(current, stat)
        if a ~= b then return a > b and "replace" or "keep" end
    end
    return relicScore(new) > relicScore(current) and "replace" or "keep"
end

local function relicLabel(relic)
    if type(relic) ~= "table" then return "-" end
    local parts = {}
    for _, b in ipairs(relic.Boosts or {}) do
        table.insert(parts, string.format("%s +%g%%", tostring(b.Type), math.floor((tonumber(b.Value) or 0) * 1000 + 0.5) / 10))
    end
    return string.format("%s (%s)", tostring(relic.Name), table.concat(parts, ", "))
end

Defense.ClaimReward = function(manual)
    local data = getPlayerData()
    local col = data and type(data.Colosseum) == "table" and data.Colosseum
    local pending = col and col.PendingReward
    if type(pending) ~= "table" then
        if manual then notify({ Title = "Pet Defense", Content = L("受け取る報酬はありません"), Type = "Info", Duration = 2.5 }) end
        return false
    end
    local choice = decideRelic(pending, col.Relic)
    if not choice then
        Defense.Status = L("報酬は手で選んでください (Relic: Manual)")
        return false
    end
    local ok = call("ClaimMinigameReward", choice)
    if ok then
        Defense.LastRelic = string.format("%s: %s", choice == "replace" and L("新しく付けた") or L("今のを残した"),
            relicLabel(choice == "replace" and pending.NewRelic or col.Relic))
        notify({ Title = "Pet Defense", Content = Defense.LastRelic, Type = "Success", Duration = 4 })
        return true
    end
    return false
end

-- ---- 自動で回す ----------------------------------------------------------
local function entrancePart()
    local island = Workspace:FindFirstChild("WaveDefence Island")
    local wd = island and island:FindFirstChild("WaveDefense")
    local part = wd and wd:FindFirstChild("Colosseum")
    if part and part:IsA("BasePart") then return part end
    return nil
end

local function moveTo(cf)
    local char = LocalPlayer.Character
    local hrp = getHRP()
    if not char or not hrp then return end
    if currentTween then pcall(function() currentTween:Cancel() end) currentTween = nil end
    pcall(function() LocalPlayer:RequestStreamAroundAsync(cf.Position, 3) end)
    char:PivotTo(cf)
    hrp.AssemblyLinearVelocity = Vector3.zero
    restoreCharacterCollisions()
end

-- 1 回分を始める。戻り値: 始まったか, 待つ秒数 or 理由
Defense.StartRun = function()
    -- 待ち時間 (ゲーム本体と同じ計算: Colosseum.Cooldown + 30 分) の間は島へ行かない
    local data = getPlayerData()
    local col = data and type(data.Colosseum) == "table" and data.Colosseum or {}
    local wait = (tonumber(col.Cooldown) or 0) + 1800 - os.time()
    if wait > 0 then return false, wait end

    local part = entrancePart()
    if not part then
        -- 島が読み込まれていない → 近くへ行って読み込ませる
        local island = Workspace:FindFirstChild("WaveDefence Island")
        local pivot = island and island:GetPivot()
        if pivot then moveTo(pivot + Vector3.new(0, 10, 0)) end
        local deadline = os.clock() + 4
        repeat task.wait(0.2) part = entrancePart() until part or os.clock() > deadline
        if not part then return false, L("WaveDefence Island が見つかりません") end
    end
    resetRun()
    -- 前に出たままの「Pet Defense / Play / Not now」の画面があれば閉じる
    pcall(function()
        local mc = isolated(require, ReplicatedStorage.Controllers.UI.MessageController)
        isolated(mc.Cancel, mc)
    end)
    -- サーバーは「入口 (Colosseum) の箱の中に立っている」時だけ開始を受け付ける。
    -- ただし入口に乗るとゲーム本体が「Play / Not now」の確認画面を出して止まってしまうので、
    -- 本体が「もう遊んでいる」と思う印 (ColosseumActive) を先に付けてから乗り、開始はスクリプトから頼む
    LocalPlayer:SetAttribute("ColosseumActive", true)
    local onTop = part.CFrame * CFrame.new(0, part.Size.Y / 2 + 3, 0)
    moveTo(CFrame.new(onTop.Position, onTop.Position + part.CFrame.LookVector))
    task.wait(0.5)
    local res = call("StartWaveDefense")
    local ok, info = false, nil
    if type(res) ~= "table" then
        info = L("サーバーから返事がありません")
    elseif res.OnCooldown then
        info = tonumber(res.Remaining) or 60
    elseif res.Error then
        info = tostring(res.Error)
    else
        ok = true
    end
    if not ok then
        -- 始まらなかった → 印を外して元に戻す
        LocalPlayer:SetAttribute("ColosseumActive", nil)
        return false, info
    end
    -- 終わった時はゲーム本体が印を見て片付け (ReturnFromArena など) をしてくれる
    Defense.Active = true
    Defense.LastEventAt = os.clock()
    Defense.Hearts = tonumber(res.Hearts) or 3
    Defense.Wave = tonumber(res.CurrentWave) or 1
    return true, nil
end

Defense.LeaveRun = function()
    call("EndWaveDefense")
    task.delay(4, Defense.CleanupUi)
end

task.spawn(function()
    local waitUntil = 0
    while scriptRunning do
        if Defense.AutoStart and os.clock() >= waitUntil then
            if Defense.Active then
                -- 決めたウェーブまで来たら抜ける (0 = 負けるまで続ける)
                if (Defense.LeaveAtWave or 0) > 0 and Defense.Wave >= Defense.LeaveAtWave then
                    Defense.Status = string.format(L("Wave %d に着いたので抜けます"), Defense.Wave)
                    Defense.LeaveRun()
                    task.wait(2)
                end
            elseif Defense.ClaimReward(false) then
                task.wait(1)
            elseif World.Blocked("Main") then
                Defense.Status = World.BlockText("Main")
                task.wait(2)
            elseif not Travel.Busy then
                local hrp = getHRP()
                local back = hrp and hrp.CFrame
                Travel.Busy = true
                Defense.Status = L("Pet Defense へ移動中...")
                local ok, info = Defense.StartRun()
                if ok then
                    Defense.Status = L("プレイ中")
                    -- 終わるまで待つ (他の自動機能はこの間は移動しない)
                    while scriptRunning and Defense.AutoStart and Defense.Active do
                        if (Defense.LeaveAtWave or 0) > 0 and Defense.Wave >= Defense.LeaveAtWave then
                            Defense.Status = string.format(L("Wave %d に着いたので抜けます"), Defense.Wave)
                            Defense.LeaveRun()
                            task.wait(2)
                        end
                        task.wait(0.5)
                    end
                    if Defense.Active then
                        Defense.LeaveRun() -- 途中で OFF にされた
                        Defense.Active = false
                    end
                    call("ReturnFromArena")
                    task.wait(1.5)
                    Defense.ClaimReward(false)
                    Defense.Status = string.format(L("終了: Wave %d まで"), Defense.LastResult or 0)
                    waitUntil = os.clock() + 2
                elseif type(info) == "number" then
                    Defense.CooldownUntil = os.clock() + info
                    Defense.Status = L("次に遊べるまで待機中")
                    waitUntil = os.clock() + math.clamp(info, 5, 120)
                else
                    Defense.Status = L("開始できませんでした: ") .. tostring(info) .. L(" (30 秒後にもう一度)")
                    waitUntil = os.clock() + 30
                end
                if back and Defense.ReturnAfter then
                    task.wait(0.3)
                    moveTo(back)
                end
                Travel.Busy = false
            end
        end
        task.wait(0.5)
    end
end)

Defense.EnemyCount = function()
    local n, golden = 0, 0
    for _, e in pairs(enemies) do
        n = n + 1
        if e.golden then golden = golden + 1 end
    end
    return n, golden
end
end)

-- ------------------------------------------------------------------------
-- Auto Fishing (FishingService)
--   ゲームのルール (FishingController / FishingConfig / FishingSim):
--     ・釣り場は Heaven 島の Heaven Falls (竿 3 本)。竿 Id は "HeavenFalls#1" のような形
--     ・Cast(竿Id, エサ, 個数, { X, Z, T }) で投げる (個数は 1 回 10 まで、T は 3 秒以内のサーバー時刻)
--     ・池には Lucky (x1.5) / Golden (x2.5) / Rare (x4, 90 秒ごとに 40% で 30 秒) の場所があり、
--       位置は FishingSim.ZonePosition(釣り場, 番号, 池, サーバー時刻) で決まる → そこへ投げると運が上がる
--     ・魚がかかると data.Fishing.Rods[Id].Hooked に入る (3 匹で糸がいっぱい → 止まる)。Reel(竿Id) で巻く
--     ・小さい魚は Bowl に入る。いっぱいになると竿が止まる → Collect() で回収
--     ・SetLoad(竿Id, 個数) で竿のエサを足す (1 本 500 まで) / ClaimRing("replace"/"keep") / ClaimGift() / Buy(商品Id)
-- ------------------------------------------------------------------------
run(function()
local RING_TIER = { Bronze = 1, Silver = 2, Gold = 3, Platinum = 4, Diamond = 5 }

local function cfg() return Mod.FishingConfig end
local function sim() return Mod.FishingSim end

local function fishingData()
    local data = getPlayerData()
    local f = data and type(data.Fishing) == "table" and data.Fishing or nil
    return data, f
end

-- サーバーが入れた実際のデータ (data.Fishing) をそのまま使う。ゲームの画面 (FishingController) と同じ。
-- (自分で FishingSim.Settle を計算すると、まだサーバーに無い魚を巻こうとして失敗していた)
local function settledData()
    local data, f = fishingData()
    if not f then return data, nil, 0 end
    local c, s = cfg(), sim()
    local cap = 0
    if c and s then
        local okSize, size = pcall(c.BowlSize, data)
        local okCap, v = pcall(s.Capacity, f, okSize and size or 0)
        cap = okCap and tonumber(v) or 0
    end
    return data, f, cap
end

-- ゲームのエラーの意味 (FishingController の文言より)
local FISH_ERR = {
    TooFar = L("釣り場から遠すぎます"), SpotLocked = L("この島がまだ解放されていません"), BowlEmpty = L("バケツが空です"),
    ReelFirst = L("先に巻く必要があります"), NotOnWater = L("水の上に投げられませんでした"), OutOfRange = L("投げる距離が遠すぎます"),
    NoBait = L("エサがありません"), RodFull = L("その竿はエサがいっぱいです"), NoRod = L("竿が台に戻っています"),
    RateLimited = L("少し待ってください"), ClaimRingFirst = L("先に指輪を選ぶ必要があります"), RodLimit = L("竿が全部出ています"),
}
local function errText(res)
    local e = type(res) == "table" and res.Error or nil
    if e == nil then return L("応答なし") end
    return FISH_ERR[e] or tostring(e)
end

local function bowlFull(f, cap)
    local okN, count = pcall(sim().BowlCount, f.Bowl or {})
    count = okN and tonumber(count) or 0
    -- CollectAt = 0 なら 1 匹でもいたら回収。容量が分からない (0) 時も、魚がいれば回収する
    local need = cap > 0 and math.max(1, math.floor(cap * (Fishing.CollectAt or 0))) or 1
    return count >= need, count
end

local function spotModel(spotId)
    for _, m in ipairs(CollectionService:GetTagged("FishingSpot")) do
        if m:IsA("Model") and m:GetAttribute("SpotId") == spotId and m:IsDescendantOf(Workspace) then
            return m
        end
    end
    return nil
end

local function firstSpot()
    local c = cfg()
    if not c or type(c.Spots) ~= "table" then return nil end
    for id, spot in pairs(c.Spots) do
        return id, spot
    end
    return nil
end

-- 今持っているエサの中から、設定どおりに 1 つ選ぶ
local function chooseBait(owned)
    local c = cfg()
    if not c then return nil end
    local best, bestScore = nil, -math.huge
    for key, n in pairs(owned or {}) do
        local bait = c.Baits[key]
        if bait and n > 0 and Fishing.UseBaits[key] ~= false then
            local score
            if Fishing.BaitMode == "Fastest" then
                score = -(bait.Interval or 900)
            elseif Fishing.BaitMode == "Save Rare" then
                score = -(bait.Order or 0) -- 安いエサから使う
            else
                score = (bait.Luck or 1) * 1000 - (bait.Interval or 900) / 100 -- Best Luck
            end
            if bait.Gift then score = score + 1e6 end -- プレゼントのエサ (15 秒で大物) は最優先
            if score > bestScore then best, bestScore = key, score end
        end
    end
    return best
end

-- 投げる先: 今出ている一番いい場所 (届く範囲で)。無ければ池の中の届く所
local function aimPoint(spotId, spot, model)
    local cast = model:FindFirstChild("Cast")
    local pondPart = model:FindFirstChild("Pond")
    if not cast or not pondPart then return nil end
    local c, s = cfg(), sim()
    local pond = { X = pondPart.Position.X, Z = pondPart.Position.Z, RadiusX = pondPart.Size.X / 2, RadiusZ = pondPart.Size.Z / 2 }
    local minD, maxD = (c.Cast and c.Cast.MinDistance or 4) + 0.5, (c.Cast and c.Cast.MaxDistance or 36) - 0.5
    local t = Workspace:GetServerTimeNow()
    local function reachable(x, z)
        local d = Vector2.new(x - cast.Position.X, z - cast.Position.Z).Magnitude
        if d < minD or d > maxD then return false end
        local ok, inside = pcall(s.InPond, pond, x, z)
        return not ok or inside
    end
    local bestX, bestZ, bestLuck, bestZone = nil, nil, 0, nil
    if Fishing.AimZones and s and type(spot.Zones) == "table" then
        for i, key in ipairs(spot.Zones) do
            local zone = c.Zones[key]
            local shown = isolated(s.ZoneShown, spot, i, t)
            if zone and (tonumber(shown) or 0) > 0 and zone.Luck > bestLuck then
                local x, z = isolated(s.ZonePosition, spot, i, pond, t)
                if x and z and reachable(x, z) then
                    bestX, bestZ, bestLuck, bestZone = x, z, zone.Luck, key
                end
            end
        end
    end
    if not bestX then
        -- 池の真ん中に向かって、届く距離のところ
        local dir = Vector2.new(pond.X - cast.Position.X, pond.Z - cast.Position.Z)
        local dist = math.clamp(dir.Magnitude, minD, maxD)
        local unit = dir.Magnitude > 0.01 and dir.Unit or Vector2.new(0, 1)
        bestX, bestZ = cast.Position.X + unit.X * dist, cast.Position.Z + unit.Y * dist
    end
    return { X = bestX, Z = bestZ, T = Workspace:GetServerTimeNow() }, bestZone
end

-- 指輪の点数。"Best" はランク重視、"Fishing Luck" などはその効果の大きさで比べる
local RING_FOCUS = { ["Fishing Luck"] = "FishingLuck", ["Catch Speed"] = "CatchSpeed", ["Bait Saver"] = "BaitSaver", ["Variant Luck"] = "VariantLuck" }
local function ringScore(ring)
    if type(ring) ~= "table" then return -1 end
    local c = cfg()
    local def = c and c.Rings and c.Rings[ring.Name]
    local tier = def and RING_TIER[def.Tier] or 0
    local total, focused = 0, 0
    local focus = RING_FOCUS[Fishing.RingMode]
    for _, b in ipairs(type(ring.Boosts) == "table" and ring.Boosts or {}) do
        local v = tonumber(b.Value) or 0
        total = total + v
        if b.Type == focus then focused = focused + v end
    end
    if focus then return focused * 1000 + tier + total end
    return tier * 10 + total
end

local function call(name, ...)
    local remote = Fishing.Remotes[name]
    if not remote then return nil end
    return isolated(remote.InvokeServer, remote, ...)
end

-- この竿はもう動かない? (エサ切れで、同じエサの在庫も無い → 外して別のエサで投げ直す)
local function deadRod(rod, owned)
    return (rod.Left or 0) <= 0 and (type(rod.Hooked) ~= "table" or #rod.Hooked == 0) and (owned[rod.Bait] or 0) <= 0
end

-- やることがあるか (移動する前に確かめる)
local function workToDo()
    local data, f, cap = settledData()
    if not f then return false, L("Fishing のデータがありません") end
    local c = cfg()
    if not c then return false, L("FishingConfig を読めません") end
    local _, spot = firstSpot()
    if not spot then return false, L("釣り場が見つかりません") end
    local okOpen, open = pcall(c.SpotOpen, data, spot, nil)
    if okOpen and not open then return false, string.format(L("%s がまだ解放されていません"), tostring(spot.Island)) end

    local rods = type(f.Rods) == "table" and f.Rods or {}
    local owned = type(f.Bait) == "table" and f.Bait or {}
    if type(f.PendingRing) == "table" and Fishing.RingMode ~= "Manual" then return true end
    local rodCount, limit = 0, 3
    pcall(function() limit = c.RodLimit(data) end)
    for _, rod in pairs(rods) do
        rodCount = rodCount + 1
        local hooked = type(rod.Hooked) == "table" and #rod.Hooked or 0
        if Fishing.AutoReel and hooked >= math.min(Fishing.ReelAt or 1, c.MaxHooked or 3) then return true end
        if Fishing.KeepLoaded and (rod.Left or 0) < math.max(1, (Fishing.LoadTarget or 50) / 2) and (owned[rod.Bait] or 0) > 0 then return true end
        if Fishing.AutoCast and deadRod(rod, owned) and chooseBait(owned) then return true end
    end
    if Fishing.AutoCast and rodCount < math.min(limit, spot.Slots or 3) and chooseBait(owned) then return true end
    if Fishing.AutoCollect and sim() and bowlFull(f, cap or 0) then return true end
    return false, L("待機中 (竿が釣っています)")
end

-- 釣り場で 1 回分の作業をする
Fishing.DoWork = function()
    local data, f, cap = settledData()
    if not f then return 0 end
    local c = cfg()
    local spotId, spot = firstSpot()
    local model = spotId and spotModel(spotId)
    if not model then return 0 end
    local actions = 0

    -- 1. 指輪
    if type(f.PendingRing) == "table" and Fishing.RingMode ~= "Manual" then
        local choice
        if f.Ring == nil or Fishing.RingMode == "Always New" then choice = "replace"
        elseif Fishing.RingMode == "Always Keep" then choice = "keep"
        else choice = ringScore(f.PendingRing) > ringScore(f.Ring) and "replace" or "keep" end
        local res = call("ClaimRing", choice)
        if type(res) == "table" and res.Success then
            actions = actions + 1
            local def = c.Rings and c.Rings[f.PendingRing.Name]
            Fishing.LastRing = string.format("%s: %s", choice == "replace" and L("付け替えた") or L("残した"),
                def and def.Name or tostring(f.PendingRing.Name))
            if Webhook and Webhook.Feature then
                Webhook:Feature("Fishing", { title = "💍 " .. tostring(def and def.Name or f.PendingRing.Name), color = 0x64D2FF,
                    description = L("Fishing Ring を") .. (choice == "replace" and L("付け替えました") or L("見送りました (今の方が良い)")) })
            end
        end
    end

    -- 2. かかった魚を巻く (糸がいっぱい = 3 匹で竿が止まるので、その前に)
    if Fishing.AutoReel then
        for rodId, rod in pairs(type(f.Rods) == "table" and f.Rods or {}) do
            local hooked = type(rod.Hooked) == "table" and #rod.Hooked or 0
            for _ = 1, hooked do
                local res = call("Reel", rodId)
                if type(res) == "table" and res.Success then
                    actions = actions + 1
                    Fishing.Reeled = Fishing.Reeled + 1
                    if res.Pet then
                        Fishing.LastBig = tostring(res.Pet)
                        if Webhook and Webhook.Feature then
                            Webhook:Feature("Fishing", { title = "🎣 " .. tostring(res.Pet), color = 0x64D2FF,
                                description = L("Auto Fishing で釣れました"), pet = tostring(res.Pet), rare = true })
                        end
                    end
                    task.wait(0.25)
                    if (tonumber(res.Left) or 0) <= 0 then break end
                else
                    Fishing.Status = L("巻けませんでした: ") .. errText(res)
                    Fishing.LastError = Fishing.Status
                    break
                end
            end
        end
    end

    -- 3. バケツを空にする
    if Fishing.AutoCollect and sim() then
        data, f, cap = settledData()
        if bowlFull(f, cap or 0) then
            local res = call("Collect")
            if type(res) == "table" and res.Success then
                actions = actions + 1
                for _, n in pairs(type(res.Fish) == "table" and res.Fish or {}) do
                    Fishing.Collected = Fishing.Collected + (tonumber(n) or 0)
                end
            elseif not (type(res) == "table" and res.Error == "BowlEmpty") then
                Fishing.Status = L("回収できませんでした: ") .. errText(res)
                Fishing.LastError = Fishing.Status
            end
        end
    end

    -- 4. エサを足す (放っておいても止まらないように) / 動かない竿は外す
    data, f = settledData()
    local owned = table.clone(type(f.Bait) == "table" and f.Bait or {})
    local current = table.clone(type(f.Rods) == "table" and f.Rods or {})
    for rodId, rod in pairs(current) do
        local have = owned[rod.Bait] or 0
        local target = math.min(Fishing.LoadTarget or 50, c.MaxLoad or 500)
        if Fishing.KeepLoaded and have > 0 and (rod.Left or 0) < target then
            local want = math.min(target, (rod.Left or 0) + have)
            local res = call("SetLoad", rodId, want)
            if type(res) == "table" and res.Success then
                actions = actions + 1
                owned[rod.Bait] = math.max(0, have - (tonumber(res.Moved) or (want - (rod.Left or 0))))
            end
        elseif Fishing.AutoCast and deadRod(rod, owned) and chooseBait(owned) then
            local res = call("Remove", rodId)
            if type(res) == "table" and res.Success then
                actions = actions + 1
                current[rodId] = nil
                task.wait(0.3)
            end
        end
    end

    -- 5. 空いている竿を投げる (今出ている一番いい場所へ)
    if Fishing.AutoCast then
        local count, limit = 0, 3
        for _ in pairs(current) do count = count + 1 end
        pcall(function() limit = c.RodLimit(data) end)
        for slot = 1, math.max(spot.Slots or 3, limit) do
            if count >= limit then break end
            local rodId = c.RodId(spotId, slot)
            if current[rodId] == nil then
                local bait = chooseBait(owned)
                if not bait then
                    Fishing.Status = L("エサがありません")
                    break
                end
                local load = math.min(owned[bait] or 0, (c.Cast and c.Cast.Load) or 10)
                local aim, zone = aimPoint(spotId, spot, model)
                if aim then
                    local res = call("Cast", rodId, bait, load, aim)
                    if type(res) == "table" and res.Success then
                        actions = actions + 1
                        count = count + 1
                        owned[bait] = (owned[bait] or 0) - load
                        Fishing.Casts = Fishing.Casts + 1
                        if zone then Fishing.ZoneHits = Fishing.ZoneHits + 1 end
                        task.wait(0.4)
                    else
                        Fishing.Status = L("投げられませんでした: ") .. errText(res)
                        Fishing.LastError = Fishing.Status
                    end
                end
            end
        end
    end
    return actions
end

local function moveTo(cf)
    local char = LocalPlayer.Character
    local hrp = getHRP()
    if not char or not hrp then return end
    if currentTween then pcall(function() currentTween:Cancel() end) currentTween = nil end
    pcall(function() LocalPlayer:RequestStreamAroundAsync(cf.Position, 3) end)
    char:PivotTo(cf)
    hrp.AssemblyLinearVelocity = Vector3.zero
    restoreCharacterCollisions()
end

-- 釣り場の、竿を投げる所の横に立つ
local function standAtSpot(model)
    local cast = model:FindFirstChild("Cast")
    local root = model:FindFirstChild("RootPart") or cast
    -- バケツ (回収するところ) の横に立つ。竿もバケツと同じドックの上にある
    local stand = model:FindFirstChild("Stand")
    local bowl = stand and stand:FindFirstChild("FishBowl")
    if bowl and (bowl:IsA("Model") or bowl:IsA("BasePart")) then
        local bpos = bowl:IsA("Model") and bowl:GetPivot().Position or bowl.Position
        local toward = root and root:IsA("BasePart") and (root.Position - bpos) * Vector3.new(1, 0, 1) or Vector3.new(0, 0, 1)
        toward = toward.Magnitude > 0.5 and toward.Unit or Vector3.new(0, 0, 1)
        local p = bpos + toward * 3 + Vector3.new(0, 3, 0)
        moveTo(CFrame.new(p, Vector3.new(bpos.X, p.Y, bpos.Z)))
        return true
    end
    if not (root and root:IsA("BasePart")) then return false end
    local pos = root.Position
    -- 投げる所 (Cast) の方へ少しだけ寄る (中心から最大 6 studs)
    if cast and cast:IsA("BasePart") then
        local d = (cast.Position - root.Position) * Vector3.new(1, 0, 1)
        if d.Magnitude > 0.5 then pos = pos + d.Unit * math.min(d.Magnitude * 0.5, 6) end
    end
    local top = math.max(root.Position.Y + root.Size.Y / 2, cast and cast:IsA("BasePart") and cast.Position.Y or -math.huge) + 3
    local stand = Vector3.new(pos.X, top, pos.Z)
    local face = cast and cast:IsA("BasePart") and cast.Position or root.Position
    moveTo(CFrame.new(stand, Vector3.new(face.X, stand.Y, face.Z)))
    return true
end

-- 移動して作業する (Travel.Busy で他の機能の移動を止める)
Fishing.Visit = function(manual)
    if Travel.Busy then return false, "busy" end
    local spotId = firstSpot()
    local hrp = getHRP()
    if not spotId or not hrp then return false, L("キャラクター / 釣り場がありません") end
    local back = hrp.CFrame
    Travel.Busy = true
    local ok, result, detail = pcall(function()
        local model = spotModel(spotId)
        if not model then
            local tries = {}
            if Fishing.KnownSpot then table.insert(tries, Fishing.KnownSpot) end
            local landing = IslandLandingPositions[(cfg().Spots[spotId] or {}).Island or "Heaven"]
            if landing then
                table.insert(tries, landing)
                for i = 0, 3 do
                    local ang = i * math.pi / 2
                    table.insert(tries, landing + Vector3.new(math.cos(ang) * 180, 0, math.sin(ang) * 180))
                end
            end
            for _, pos in ipairs(tries) do
                moveTo(CFrame.new(pos + Vector3.new(0, 5, 0)))
                local deadline = os.clock() + 4
                repeat task.wait(0.2) model = spotModel(spotId) until model or os.clock() > deadline
                if model then break end
            end
        end
        if not model then return false, L("釣り場のモデルが見つかりません (Heaven の Heaven Falls)") end
        local rp = model:FindFirstChild("RootPart")
        if rp and rp:IsA("BasePart") and Fishing.KnownSpot ~= rp.Position then
            Fishing.KnownSpot = rp.Position
            pcall(function()
                if type(writefile) ~= "function" then return end
                if type(isfolder) == "function" and type(makefolder) == "function" and not isfolder("Larphub") then makefolder("Larphub") end
                writefile("Larphub/fishing_spot.json", HttpService:JSONEncode({ rp.Position.X, rp.Position.Y, rp.Position.Z }))
            end)
        end
        standAtSpot(model)
        task.wait(0.6)
        local n = Fishing.DoWork()
        return true, n
    end)
    if Fishing.ReturnAfter or manual then
        task.wait(0.2)
        moveTo(back)
    end
    Travel.Busy = false
    if not ok then return false, tostring(result) end
    return result, detail
end

-- 状態の文字 (UI 用)
Fishing.Describe = function()
    local _, f, cap = settledData()
    if not f then return L("Fishing のデータがありません") end
    local c, s = cfg(), sim()
    if not c then return L("FishingConfig を読めません") end
    local limit = 3
    pcall(function() limit = c.RodLimit(getPlayerData()) end)
    local spotId, spot = firstSpot()
    local t = math.floor(Workspace:GetServerTimeNow())
    local lines = {}
    for slot = 1, math.min(limit, math.max(spot and spot.Slots or 3, limit)) do
        local rod = spotId and type(f.Rods) == "table" and f.Rods[c.RodId(spotId, slot)]
        if rod then
            local bait = c.Baits[rod.Bait]
            local hooked = type(rod.Hooked) == "table" and #rod.Hooked or 0
            local nextIn = type(rod.Next) == "number" and math.max(0, rod.Next - t) or nil
            table.insert(lines, string.format(L("竿 %d: %s ×%d  ·  かかった %d%s"), slot, bait and bait.Name or tostring(rod.Bait),
                rod.Left or 0, hooked, nextIn and string.format(L("  ·  次 %d:%02d"), math.floor(nextIn / 60), nextIn % 60) or ""))
        else
            table.insert(lines, string.format(L("竿 %d: 空き"), slot))
        end
    end
    if s and (cap or 0) > 0 then
        local _, count = bowlFull(f, cap)
        table.insert(lines, string.format(L("バケツ: %d / %d"), count, cap))
    end
    if type(f.Ring) == "table" then
        local def = c.Rings and c.Rings[f.Ring.Name]
        table.insert(lines, L("指輪: ") .. (def and def.Name or tostring(f.Ring.Name)))
    end
    local baits = {}
    for key, n in pairs(type(f.Bait) == "table" and f.Bait or {}) do
        if n > 0 then table.insert(baits, string.format("%s ×%d", c.Baits[key] and c.Baits[key].Name or key, n)) end
    end
    table.sort(baits)
    table.insert(lines, L("エサ: ") .. (#baits > 0 and table.concat(baits, ", ") or L("なし")))
    return table.concat(lines, "\n")
end

-- ショップでエサを買う (選んだエサだけ。3 時間ごとに品ぞろえが変わる)
local failedAt = {}
local function autoBuy()
    local c, s = cfg(), sim()
    if not (c and s and c.Shop) then return end
    local _, f = fishingData()
    if not f then return end
    local window = math.floor(Workspace:GetServerTimeNow() / (c.Shop.WindowSeconds or 10800))
    local okO, offers = pcall(s.ShopOffers, window, {})
    if not okO or type(offers) ~= "table" then return end
    for _, offer in ipairs(offers) do
        local key = window .. ":" .. tostring(offer.Id)
        if Fishing.BuyBaits[offer.Bait] and not offer.Currency and not failedAt[key] then
            local okL, left = pcall(s.ShopLeft, f.Shop, window, offer)
            left = okL and tonumber(left) or 0
            for _ = 1, left do
                local res = call("Buy", offer.Id)
                if type(res) == "table" and res.Success then
                    Fishing.Bought = Fishing.Bought + (tonumber(res.Amount) or 0)
                else
                    failedAt[key] = true -- お金が足りない等 → この時間帯はもう試さない
                    break
                end
                task.wait(0.3)
            end
        end
    end
end

pcall(function()
    if type(isfile) == "function" and type(readfile) == "function" and isfile("Larphub/fishing_spot.json") then
        local v = HttpService:JSONDecode(readfile("Larphub/fishing_spot.json"))
        if type(v) == "table" and tonumber(v[1]) and tonumber(v[2]) and tonumber(v[3]) then
            Fishing.KnownSpot = Vector3.new(tonumber(v[1]), tonumber(v[2]), tonumber(v[3]))
        end
    end
end)

task.spawn(function()
    local nextVisit, nextGift, nextBuy = 0, 0, 0
    while scriptRunning do
        if Fishing.Enabled and World.Blocked("Main") then
            Fishing.Status = World.BlockText("Main")
        elseif Fishing.Enabled and not Defense.Active then
            local t = os.clock()
            if Fishing.AutoGift and t >= nextGift then
                nextGift = t + 300
                call("ClaimGift") -- 受け取れない時は何もしない (サーバーが断る)
            end
            if next(Fishing.BuyBaits) ~= nil and t >= nextBuy then
                nextBuy = t + 60
                pcall(autoBuy)
            end
            -- バケツに魚がいたら、まずその場で回収を頼む (遠すぎると言われた時は釣り場で回収する)
            if Fishing.AutoCollect and t >= (Fishing.NextQuickCollect or 0) then
                Fishing.NextQuickCollect = t + 20
                local okD, full = pcall(function()
                    local _, f0, cap0 = settledData()
                    return f0 ~= nil and (bowlFull(f0, cap0 or 0))
                end)
                if okD and full then
                    local res = call("Collect")
                    if type(res) == "table" and res.Success then
                        for _, n in pairs(type(res.Fish) == "table" and res.Fish or {}) do
                            Fishing.Collected = Fishing.Collected + (tonumber(n) or 0)
                        end
                        Fishing.Status = L("バケツを回収しました")
                    end
                end
            end
            if t >= nextVisit and not Travel.Busy then
                local need, why = workToDo()
                if need then
                    Fishing.Status = L("釣り場で作業中...")
                    Fishing.LastError = nil
                    local ok, info = Fishing.Visit(false)
                    if ok then
                        Fishing.Status = string.format(L("作業しました (%s 件)%s"), tostring(info or "?"),
                            Fishing.LastError and ("  ·  " .. Fishing.LastError) or "")
                    elseif info ~= "busy" then
                        Fishing.Status = L("できませんでした: ") .. tostring(info)
                    end
                    nextVisit = os.clock() + math.max(5, Fishing.Interval or 30)
                else
                    Fishing.Status = tostring(why or L("待機中"))
                    nextVisit = os.clock() + 5
                end
            end
        end
        task.wait(1)
    end
end)
end)

-- ------------------------------------------------------------------------
-- Auto Break の対象フィルター
--   ゲームの BreakableConfig / IslandBreakableConfig で種類を分ける:
--     Chest  = Chest / WorldChest / Crate / CoinPile / ClickerChest / Neon Cat Chest など (動かない)
--     Mob    = 島の動く敵 (Fluffy Cloud / Giant Pumpkin / Glow Mushroom ... 跳ねて逃げる。Honey Pot の材料が出る)
--     Meteor = 隕石イベント
--     Event  = そのほかのイベント物 (卵ドロップなど)
-- ------------------------------------------------------------------------
run(function()
-- 読めなかった時のための、ダンプから写した動く敵の一覧
local MOB_FALLBACK = {
    IslandSky = { Id = "SkyIsland", Island = "Sky Island", Title = "Fluffy Cloud" },
    IslandAutumn = { Id = "Autumn", Island = "Autumn", Title = "Giant Pumpkin" },
    IslandMushroom = { Id = "Mushroom", Island = "Mushroom", Title = "Glow Mushroom" },
    IslandDesert = { Id = "Desert", Island = "Desert", Title = "Prickly Cactus" },
    IslandCrystal = { Id = "CrystalCave", Island = "Crystal Cave", Title = "Crystal Cluster" },
    IslandShadow = { Id = "ShadowRelm", Island = "Shadow Realm", Title = "Void Crystal" },
    IslandVolcano = { Id = "Volcano", Island = "Volcano", Title = "Magma Rock" },
}
local CHEST_TYPES = { Chest = true, WorldChest = true, Crate = true, CoinPile = true }

local mobTypes = {}
run(function()
    local cfg = Mod.IslandBreakableConfig
    if type(cfg) == "table" and type(cfg.Spots) == "table" then
        for _, spot in pairs(cfg.Spots) do
            if type(spot) == "table" and spot.Type then
                mobTypes[spot.Type] = { Id = spot.Id, Island = spot.Island, Title = spot.Title }
            end
        end
    end
    if next(mobTypes) == nil then mobTypes = MOB_FALLBACK end
end)
Chest.MobTypes = mobTypes

-- 種類と (動く敵なら) 島の名前
Chest.KindOf = function(obj)
    local t = obj:GetAttribute("BreakableType")
    if type(t) == "string" then
        local mob = mobTypes[t]
        if mob then return "Mob", mob.Island end
        if CHEST_TYPES[t] or string.find(string.lower(t), "chest", 1, true) then return "Chest" end
        local def = Mod.BreakableConfig and Mod.BreakableConfig.Types and Mod.BreakableConfig.Types[t]
        if def and def.DisplayName == "Meteor" then return "Meteor" end
        if string.find(string.lower(t), "meteor", 1, true) then return "Meteor" end
        return "Event"
    end
    if string.find(string.lower(obj.Name), "chest", 1, true) then return "Chest" end
    return "Other"
end

local function kindWanted(kind)
    local mode = Chest.TargetMode
    if mode == "Chests Only" then return kind == "Chest" end
    if mode == "Mobs Only" then return kind == "Mob" end
    if mode == "Custom" then return Chest.Kinds[kind] == true end
    return true
end

-- この対象を壊してよいか (isBreakableTarget の最後で呼ばれる)
Chest.Allowed = function(obj)
    if World.Guard then
        local cf = getChestCFrame(obj)
        if cf and World.BlockedAt(cf.Position) then return false end
    end
    local ok, kind, island = pcall(Chest.KindOf, obj)
    if not ok then return true end
    if not kindWanted(kind) then return false end
    if kind == "Mob" and island and Chest.MobIslands[island] == false then return false end
    return true
end

local RANK = {
    ["Mobs First"] = { Mob = 0, Chest = 1, Meteor = 1, Event = 1, Other = 2 },
    ["Chests First"] = { Chest = 0, Mob = 1, Meteor = 1, Event = 1, Other = 2 },
    ["Events First"] = { Meteor = 0, Event = 0, Chest = 1, Mob = 1, Other = 2 },
}
-- 並べ方 (同じ優先度なら近い順)
Chest.Before = function(a, b)
    local rank = RANK[Chest.Priority]
    if rank then
        if a.rank == nil then local ok, k = pcall(Chest.KindOf, a.object) a.rank = rank[ok and k or "Other"] or 2 end
        if b.rank == nil then local ok, k = pcall(Chest.KindOf, b.object) b.rank = rank[ok and k or "Other"] or 2 end
        if a.rank ~= b.rank then return a.rank < b.rank end
    end
    return a.dist < b.dist
end

-- 動く敵が今出ているか (倒した後はしばらく出てこない: data.IslandBreakables[Id] = 次に出る時刻)
local function mobReadyOn(island)
    local data = getPlayerData()
    local ready = data and type(data.IslandBreakables) == "table" and data.IslandBreakables or {}
    local now = Workspace:GetServerTimeNow()
    for _, mob in pairs(mobTypes) do
        if mob.Island == island and Chest.MobIslands[island] ~= false then
            local at = tonumber(ready[mob.Id]) or 0
            if at <= now then return true end
        end
    end
    return false
end
Chest.MobReadyOn = mobReadyOn

-- 島めぐりの行き先を絞る (動く敵だけの時は、敵が出ている島だけ回る)
Chest.FilterHop = function(list)
    local mobsOnly = Chest.TargetMode == "Mobs Only"
        or (Chest.TargetMode == "Custom" and Chest.Kinds.Mob and not Chest.Kinds.Chest and not Chest.Kinds.Meteor and not Chest.Kinds.Event)
    if not mobsOnly then return list end
    local out = {}
    for _, island in ipairs(list) do
        if Chest.SkipCooldownMobs then
            if mobReadyOn(island) then table.insert(out, island) end
        elseif Chest.MobIslands[island] ~= false then
            for _, mob in pairs(mobTypes) do
                if mob.Island == island then table.insert(out, island) break end
            end
        end
    end
    return out
end

Chest.OnBroken = function(obj)
    local ok, kind = pcall(Chest.KindOf, obj)
    kind = ok and kind or "Other"
    Chest.KindCounts[kind] = (Chest.KindCounts[kind] or 0) + 1
end
end)

-- ------------------------------------------------------------------------
-- 共通: マシンの近くへ行って用事を済ませ、元の場所へ戻る
-- ------------------------------------------------------------------------
run(function()
local function moveTo(cf)
    local char = LocalPlayer.Character
    local hrp = getHRP()
    if not char or not hrp then return false end
    if currentTween then pcall(function() currentTween:Cancel() end) currentTween = nil end
    pcall(function() LocalPlayer:RequestStreamAroundAsync(cf.Position, 3) end)
    char:PivotTo(cf)
    hrp.AssemblyLinearVelocity = Vector3.zero
    restoreCharacterCollisions()
    return true
end

-- ゲームの InteractionPoint (Golden / Diamond / Rainbow / Enchant の床の丸) を探す
local function findPoint(name)
    -- ゲームの InteractionPoint (床の丸)。Part の時も Model の時もある。
    -- 同じ名前が何個もある (Rainbow は 3 つの島) ので一番近いものを返す
    local hrp = getHRP()
    local best, bestDist = nil, math.huge
    for _, p in ipairs(CollectionService:GetTagged("InteractionPoint")) do
        if p.Name == name and (p:IsA("BasePart") or p:IsA("Model")) and p:IsDescendantOf(Workspace) then
            local pos = p:IsA("BasePart") and p.Position or p:GetPivot().Position
            local d = hrp and (hrp.Position - pos).Magnitude or 0
            if d < bestDist then best, bestDist = p, d end
        end
    end
    if best then return best end
    local folder = Workspace:FindFirstChild("InteractionPoints")
    local p = folder and folder:FindFirstChild(name)
    if p and (p:IsA("BasePart") or p:IsA("Model")) then return p end
    return nil
end

local function boxOf(obj)
    if obj:IsA("BasePart") then return obj.CFrame, obj.Size end
    return obj:GetBoundingBox()
end

-- 丸の外側 (メニューが開かない所) で、近い位置
-- パッド (床の丸) の真ん中の上に立つ。ゲームはパッドの上に立っている時だけマシンを使わせる
local function onPad(obj)
    local cf, size
    if obj:IsA("BasePart") then
        cf, size = obj.CFrame, obj.Size
    else
        -- Model の時は中の一番大きい平らな Part を床とみなす (飾りで高さが変わらないように)
        local floor, area = nil, 0
        for _, d in ipairs(obj:GetDescendants()) do
            if d:IsA("BasePart") and d.Size.X * d.Size.Z > area then floor, area = d, d.Size.X * d.Size.Z end
        end
        if floor then cf, size = floor.CFrame, floor.Size else cf, size = obj:GetBoundingBox() end
    end
    local top = cf.Position + Vector3.new(0, size.Y / 2 + 3, 0)
    local look = cf.LookVector * Vector3.new(1, 0, 1)
    look = look.Magnitude > 0.1 and look.Unit or Vector3.new(0, 0, 1)
    return CFrame.new(top, top + look)
end

local function besidePart(obj)
    local cf, size = boxOf(obj)
    local look = cf.LookVector * Vector3.new(1, 0, 1)
    look = look.Magnitude > 0.1 and look.Unit or Vector3.new(0, 0, 1)
    local pos = cf.Position + look * (math.max(size.X, size.Z) / 2 + 5)
    pos = Vector3.new(pos.X, cf.Position.Y - size.Y / 2 + 3, pos.Z)
    return CFrame.new(pos, Vector3.new(cf.Position.X, pos.Y, cf.Position.Z))
end

-- マシン本体のモデルの名前 (InteractionPoint が読み込まれていない時の手がかり)
local MODEL_NAMES = { Diamond = "DiamondMachine", Rainbow = "RainbowMachine", Enchant = "EnchantMachine", Golden = "GoldenMachine" }
local known = {} -- 一度見つけた場所は覚えておく (Larphub/points.json にも保存して、次回も使う)
local POINTS_FILE = "Larphub/points.json"
pcall(function()
    if type(isfile) == "function" and type(readfile) == "function" and isfile(POINTS_FILE) then
        local saved = HttpService:JSONDecode(readfile(POINTS_FILE))
        for name, v in pairs(type(saved) == "table" and saved or {}) do
            if type(v) == "table" and tonumber(v[1]) and tonumber(v[2]) and tonumber(v[3]) then
                known[name] = CFrame.new(tonumber(v[1]), tonumber(v[2]), tonumber(v[3]))
            end
        end
    end
end)
local function remember(name, cf)
    known[name] = cf
    pcall(function()
        if type(writefile) ~= "function" then return end
        if type(isfolder) == "function" and type(makefolder) == "function" and not isfolder("Larphub") then makefolder("Larphub") end
        local out = {}
        for k, c in pairs(known) do out[k] = { c.Position.X, c.Position.Y, c.Position.Z } end
        writefile(POINTS_FILE, HttpService:JSONEncode(out))
    end)
    return cf
end

local function findModel(name)
    local mname = MODEL_NAMES[name]
    if not mname then return nil end
    local m = Workspace:FindFirstChild(mname)
    if not m then
        for _, child in ipairs(Workspace:GetChildren()) do
            if child.Name ~= "DialogCameraTargets" and child.Name ~= "Camera" and not child:IsA("Terrain") then
                m = child:FindFirstChild(mname, true)
                if m then break end
            end
        end
    end
    if m and (m:IsA("Model") or m:IsA("BasePart")) then return m end
    return nil
end

-- マシンがある島 (ゲームの IslandFeatures.Stops より)。遠い島の物は読み込まれていないので、まず島へ飛ぶ
local MACHINE_ISLANDS = {
    Diamond = { "Crystal Cave" },
    Rainbow = { "Shadow Realm", "Volcano", "Heaven" },
    Enchant = { "Shadow Realm", "Heaven" },
}
pcall(function()
    local feats = isolated(require, ReplicatedStorage.Modules.Client.Game.IslandFeatures)
    if type(feats) == "table" and type(feats.Stops) == "table" then
        local found = {}
        for island, list in pairs(feats.Stops) do
            for _, key in ipairs(list) do
                found[key] = found[key] or {}
                table.insert(found[key], island)
            end
        end
        for key, islands in pairs(found) do
            if MACHINE_ISLANDS[key] then MACHINE_ISLANDS[key] = islands end
        end
    end
end)
Machines.Islands = MACHINE_ISLANDS

local function unlockedIsland(island)
    local data = getPlayerData()
    if World.Blocked(World.IslandWorld(island)) then return false end
    local map = data and data.Progression and data.Progression.UnlockedIslands
    if island == "World 2 Spawn" then return World.IsUnlocked("TimeRift", data) end
    return island == "Spawn" or (type(map) == "table" and map[island] == true)
end

-- その島へ飛んで、マシンの丸が読み込まれるのを待つ
local function searchOnIsland(name, island)
    local landing = getIslandLandingCFrame(island)
    if not landing then return nil end
    moveTo(landing)
    local deadline = os.clock() + 5
    local p = nil
    repeat
        task.wait(0.25)
        p = findPoint(name)
        if p and (getHRP().Position - (p:IsA("BasePart") and p.Position or p:GetPivot().Position)).Magnitude > 1500 then
            p = nil -- 別の島の物 (前に読み込まれた残り) は使わない
        end
    until p or os.clock() > deadline
    return p
end

local function pointCFrame(name)
    -- 近くにあればそれを使う (覚えている場所があればそこへ行ってから探す)
    local p = findPoint(name)
    local hrp = getHRP()
    if p and hrp and (hrp.Position - (p:IsA("BasePart") and p.Position or p:GetPivot().Position)).Magnitude < 1500 then
        remember(name, onPad(p))
        return known[name]
    end
    if known[name] then
        moveTo(known[name])
        local deadline = os.clock() + 3
        repeat task.wait(0.2) p = findPoint(name) until p or os.clock() > deadline
        if p then
            remember(name, onPad(p))
            return known[name]
        end
    end
    -- マシンのある島 (解放済みのもの) を順に回って探す
    local tried = {}
    for _, island in ipairs(MACHINE_ISLANDS[name] or {}) do
        if unlockedIsland(island) then
            table.insert(tried, island)
            p = searchOnIsland(name, island)
            if p then
                remember(name, onPad(p))
                return known[name]
            end
        end
    end
    -- 最後の手段: マシン本体のモデル
    local m = findModel(name)
    if m then return besidePart(m) end
    if #tried == 0 and MACHINE_ISLANDS[name] then
        Machines.LastFindError = string.format(L("%s マシンの島 (%s) がまだ解放されていません"), name, table.concat(MACHINE_ISLANDS[name], " / "))
    else
        Machines.LastFindError = string.format(L("%s マシンが見つかりません (探した島: %s)"), name, #tried > 0 and table.concat(tried, ", ") or L("なし"))
    end
    return nil
end

-- Honey Pot のマシン (Map1 の HoneyPotMachine)
local honeyModel = nil
local function honeyCFrame()
    if not (honeyModel and honeyModel:IsDescendantOf(Workspace)) then
        honeyModel = nil
        local cfg = Mod.HoneyPotConfig
        if cfg and cfg.FindMachine then
            local ok, m = pcall(cfg.FindMachine, Workspace:FindFirstChild("Map1"))
            if ok then honeyModel = m end
        end
        if not honeyModel then
            local m = Workspace:FindFirstChild("HoneyPotMachine", true)
            if m and m:IsA("Model") then honeyModel = m end
        end
    end
    if not honeyModel then return nil end
    local cf, size = honeyModel:GetBoundingBox()
    local look = cf.LookVector * Vector3.new(1, 0, 1)
    look = look.Magnitude > 0.1 and look.Unit or Vector3.new(0, 0, 1)
    local reach = math.min(math.max(size.X, size.Z) / 2 + 4, 18) -- ゲームの範囲は 25
    local pos = cf.Position + look * reach
    pos = Vector3.new(pos.X, cf.Position.Y - size.Y / 2 + 3, pos.Z)
    return CFrame.new(pos, Vector3.new(cf.Position.X, pos.Y, cf.Position.Z))
end

-- where: "Diamond" / "Rainbow" / "Enchant" / "Honey"。fn の戻り値をそのまま返す
-- stay = true なら戻らない (呼んだ側が Machines.Leave を呼ぶ)
Machines.Visit = function(where, fn, returnAfter)
    if Travel.Busy or Defense.Active then return nil, "busy" end
    local MAIN_ONLY = { Diamond = true, Rainbow = true, Enchant = true, Fusion = true, Honey = true }
    if MAIN_ONLY[where] and World.Blocked("Main") then return nil, World.BlockText("Main") end
    local hrp = getHRP()
    if not hrp then return nil, L("キャラクターがいません") end
    local back = hrp.CFrame
    Travel.Busy = true
    local ok, a, b = pcall(function()
        local cf
        if where == "Honey" then
            cf = honeyCFrame()
            if not cf then
                local landing = getIslandLandingCFrame("Sky Island")
                if landing then
                    moveTo(landing)
                    local deadline = os.clock() + 5
                    repeat task.wait(0.25) cf = honeyCFrame() until cf or os.clock() > deadline
                end
                if not cf then Machines.LastFindError = L("Honey Pot のマシンが見つかりません (Sky Island)") end
            end
        else
            cf = pointCFrame(where)
        end
        if not cf then
            return nil, Machines.LastFindError or (where .. L(" が見つかりません"))
        end
        Machines.LastFindError = nil
        moveTo(cf)
        task.wait(0.4)
        return fn()
    end)
    local h = getHRP()
    if returnAfter and h and (h.Position - back.Position).Magnitude > 3 then
        task.wait(0.2)
        moveTo(back)
    end
    Travel.Busy = false
    if not ok then return nil, tostring(a) end
    return a, b
end
Machines.MoveTo = moveTo
Machines.FindPoint = findPoint
end)

-- ------------------------------------------------------------------------
-- Auto Diamond (Golden → Diamond) / Auto Rainbow (Diamond → Rainbow = "Shiny" マシン)
--   MachineService.RE.MachineCraftRequested:
--     Diamond: { Action = "Craft", Machine = "Diamond", PetIds = {...} }  (同じペット 1〜5 体、5 体で 100%)
--     Rainbow: { Action = "Start", Machine = "Shiny", PetIds = {...} }   (同じ Diamond ペット 2〜5 体、多いほど早い)
--              { Action = "Claim", Machine = "Shiny", CraftId = id }    (data.Machines.Shiny.Queue、最大 3 つ)
--   結果は MachineCraftResult で届く
-- ------------------------------------------------------------------------
run(function()
local DIAMOND_CHANCE = { 20, 40, 60, 80, 100 }
local RAINBOW_TIME = { [2] = 18000, [3] = 9000, [4] = 3600, [5] = 30 }
pcall(function()
    local cfg = Mod.MachineConfig
    if cfg and cfg.Diamond and cfg.Diamond.Chances then DIAMOND_CHANCE = cfg.Diamond.Chances end
    if cfg and cfg.Shiny and cfg.Shiny.Durations then
        RAINBOW_TIME = {}
        for i, sec in ipairs(cfg.Shiny.Durations) do RAINBOW_TIME[i] = sec end
    end
end)
Machines.DiamondChance = DIAMOND_CHANCE
Machines.RainbowTime = RAINBOW_TIME

-- 種類ごとにまとめた、使ってよいペット
Machines.Groups = function(tier, keepEquipped, protectSecrets)
    local data = getPlayerData()
    local pets = data and data.Pets
    local out = {}
    if not (pets and type(pets.Owned) == "table") then return out end
    local equipped = {}
    for _, id in pairs(type(pets.Equipped) == "table" and pets.Equipped or {}) do equipped[id] = true end
    for id, pet in pairs(pets.Owned) do
        if type(pet) == "table" and pet.Tier == tier and pet.Locked ~= true and pet.Frozen == nil
            and not (keepEquipped and equipped[id])
            and not (protectSecrets and string.find(tostring(pet.Rarity or ""), "Secret", 1, true)) then
            local g = out[pet.Name]
            if not g then
                g = { Name = pet.Name, Rarity = pet.Rarity, Ids = {} }
                out[pet.Name] = g
            end
            table.insert(g.Ids, id)
        end
    end
    return out
end

-- 作る種類を選ぶ (指定 → それだけ / All → 一番たくさん余っているもの)
local function pickGroup(groups, mode, selected, need, keepOne)
    local best, bestAvail = nil, 0
    for name, g in pairs(groups) do
        local avail = #g.Ids - (keepOne and 1 or 0)
        if avail >= need and (mode ~= "Selected" or name == selected) and avail > bestAvail then
            best, bestAvail = g, avail
        end
    end
    return best
end
Machines.PickGroup = pickGroup

local function fire(payload)
    if not Remotes.MachineCraft then return false end
    return pcall(function() Remotes.MachineCraft:FireServer(payload) end)
end

-- 結果を待つ (送ってから最大 sec 秒)
local function waitResult(machine, seq, sec)
    local deadline = os.clock() + sec
    repeat task.wait(0.1) until Machines.ResultSeq ~= seq and Machines.LastResult and Machines.LastResult.Machine == machine
        or os.clock() > deadline
    return Machines.ResultSeq ~= seq and Machines.LastResult or nil
end

-- 結果の知らせ
run(function()
    local ev = Remotes.MachineResult
    if not ev then return end
    track(ev.OnClientEvent:Connect(function(p)
        if type(p) ~= "table" then return end
        Machines.LastResult = p
        Machines.ResultSeq = Machines.ResultSeq + 1
        local pet = type(p.Pet) == "table" and p.Pet or nil
        if p.Success ~= true then
            Machines.LastError = tostring(p.Reason or L("失敗"))
            return
        end
        if p.Machine == "Diamond" and p.Action == "Craft" and pet then
            Machines.DiamondMade = Machines.DiamondMade + 1
            if Webhook and Webhook.Feature then
                Webhook:Feature("Diamond", { title = "💎 Diamond " .. tostring(pet.Name), color = 0x5AC8FA,
                    description = L("Auto Diamond で作りました"), pet = pet.Name, tier = "Diamond" })
            end
        elseif p.Machine == "Shiny" and p.Action == "Claim" and pet then
            Machines.RainbowMade = Machines.RainbowMade + 1
            if Webhook and Webhook.Feature then
                Webhook:Feature("Rainbow", { title = "🌈 Rainbow " .. tostring(pet.Name), color = 0xFF2D95,
                    description = L("Auto Rainbow で受け取りました"), pet = pet.Name, tier = "Rainbow", rare = true })
            end
        end
    end))
end)

-- ---- Diamond ---------------------------------------------------------------
local function diamondRound()
    local D = Machines.Diamond
    local per = math.clamp(D.PerCraft or 5, 1, 5)
    local groups = Machines.Groups("Golden", D.KeepEquipped, D.ProtectSecrets)
    local g = pickGroup(groups, D.Mode, D.Selected, per, D.KeepOne)
    if not g then
        local bestName, bestCount, total = nil, 0, 0
        for name, gg in pairs(groups) do
            total = total + #gg.Ids
            if #gg.Ids > bestCount then bestName, bestCount = name, #gg.Ids end
        end
        local need = per + (D.KeepOne and 1 or 0)
        if D.Mode == "Selected" and not D.Selected then
            D.Status = L("ギャラリーでペットを選んでください")
        elseif total == 0 then
            D.Status = L("使える Golden ペットがありません")
        else
            local name = D.Mode == "Selected" and D.Selected or bestName
            local have = groups[name] and #groups[name].Ids or 0
            D.Status = string.format(L("%s が %d/%d 体 (同じペットが %d 体いる)"), tostring(name), have, need, need)
        end
        return 0
    end
    local function craftSome()
        local made = 0
        for _ = 1, 10 do
            if not (D.Enabled and scriptRunning) then break end
            groups = Machines.Groups("Golden", D.KeepEquipped, D.ProtectSecrets)
            g = pickGroup(groups, D.Mode, D.Selected, per, D.KeepOne)
            if not g then break end
            local ids = {}
            for i = 1, per do ids[i] = g.Ids[i] end
            local seq = Machines.ResultSeq
            if not fire({ Action = "Craft", Machine = "Diamond", PetIds = ids }) then break end
            D.Crafted = D.Crafted + 1
            made = made + 1
            D.Status = string.format(L("作成中: %s ×%d (%d%%)"), g.Name, per, DIAMOND_CHANCE[per] or 0)
            local res = waitResult("Diamond", seq, 4)
            if res and res.Success ~= true then
                D.Status = L("失敗: ") .. tostring(res.Reason)
                break
            end
            task.wait(math.max(0.15, D.Delay or 0.4))
        end
        return made
    end
    if D.GoToMachine then
        local made, err = Machines.Visit("Diamond", craftSome, D.ReturnAfter)
        if made == nil and err ~= "busy" then
            D.Status = tostring(err)
            D.RetryAt = os.clock() + 30 -- マシンが見つからない等: 何度も移動し直さない
        end
        return made or 0
    end
    return craftSome()
end

-- ---- Rainbow ---------------------------------------------------------------
local function rainbowQueue()
    local data = getPlayerData()
    local m = data and type(data.Machines) == "table" and data.Machines.Shiny
    return type(m) == "table" and type(m.Queue) == "table" and m.Queue or {}
end
Machines.RainbowQueue = rainbowQueue

local function rainbowRound()
    local R = Machines.Rainbow
    local maxQueue, minPets = 3, 2
    pcall(function()
        maxQueue = Mod.MachineConfig.Shiny.MaxQueue or 3
        minPets = Mod.MachineConfig.Shiny.MinPets or 2
    end)
    local now = Workspace:GetServerTimeNow()
    local ready, used = {}, 0
    for id, entry in pairs(rainbowQueue()) do
        used = used + 1
        if type(entry) == "table" and (tonumber(entry.EndTime) or math.huge) <= now then table.insert(ready, id) end
    end
    local per = math.clamp(R.PerFuse or 5, minPets, 5)
    local groups = Machines.Groups("Diamond", R.KeepEquipped, R.ProtectSecrets)
    local need = R.UseWhatIHave and minPets or per
    local canStart = used - (R.AutoClaim and #ready or 0) < maxQueue and pickGroup(groups, R.Mode, R.Selected, need, R.KeepOne) ~= nil
    local claim = R.AutoClaim and #ready > 0
    if not claim and not canStart then
        R.Status = used >= maxQueue and string.format(L("ポッドが満杯 (%d/%d)"), used, maxQueue) or L("使える Diamond ペットがありません")
        return 0
    end
    local function work()
        local n = 0
        if claim then
            for _, id in ipairs(ready) do
                local seq = Machines.ResultSeq
                if fire({ Machine = "Shiny", Action = "Claim", CraftId = id }) then
                    waitResult("Shiny", seq, 3)
                    n = n + 1
                    used = used - 1
                end
            end
        end
        while R.Enabled and scriptRunning and used < maxQueue do
            groups = Machines.Groups("Diamond", R.KeepEquipped, R.ProtectSecrets)
            local g = pickGroup(groups, R.Mode, R.Selected, need, R.KeepOne)
            if not g then break end
            local count = math.min(per, #g.Ids - (R.KeepOne and 1 or 0))
            local ids = {}
            for i = 1, count do ids[i] = g.Ids[i] end
            local seq = Machines.ResultSeq
            if not fire({ Machine = "Shiny", Action = "Start", PetIds = ids }) then break end
            local res = waitResult("Shiny", seq, 4)
            if res and res.Success ~= true then
                R.Status = L("失敗: ") .. tostring(res.Reason)
                break
            end
            R.Started = R.Started + 1
            used = used + 1
            n = n + 1
            task.wait(0.4)
        end
        return n
    end
    if R.GoToMachine then
        local n, err = Machines.Visit("Rainbow", work, R.ReturnAfter)
        if n == nil and err ~= "busy" then
            R.Status = tostring(err)
            R.RetryAt = os.clock() + 30
        end
        return n or 0
    end
    return work()
end

task.spawn(function()
    local nextRainbow = 0
    while scriptRunning do
        local idle = not Travel.Busy and not Defense.Active and Remotes.MachineCraft ~= nil
        if Machines.Diamond.Enabled and idle and os.clock() >= (Machines.Diamond.RetryAt or 0) then
            local ok, made = pcall(diamondRound)
            if ok and (made or 0) > 0 and PetEquip.Enabled and PetEquip.EquipNow then
                task.spawn(function() task.wait(0.5) pcall(PetEquip.EquipNow) end)
            end
            local D0 = Machines.Diamond
            if D0.LimitMode == "Custom Count" and Machines.DiamondMade - (D0.MadeAtStart or 0) >= (D0.TargetCount or 5) then
                D0.Enabled = false
                D0.Status = string.format(L("%d 体作ったので止めました"), D0.TargetCount or 5)
                onUi(function() local fl = Aozora.Flags["AutoDiamond"] if fl then pcall(function() fl:Set(false) end) end end)
            elseif ok and (made or 0) > 0 then
                Machines.Diamond.Status = string.format(L("作りました (このセッション %d 回)"), Machines.Diamond.Crafted)
            elseif not ok then
                Machines.Diamond.Status = L("エラー: ") .. tostring(made)
            end
            task.wait(ok and (made or 0) > 0 and 0.5 or 3)
        end
        if Machines.Rainbow.Enabled and not Travel.Busy and not Defense.Active and os.clock() >= nextRainbow then
            local ok, n = pcall(rainbowRound)
            if not ok then Machines.Rainbow.Status = L("エラー: ") .. tostring(n) end
            local R0 = Machines.Rainbow
            if R0.LimitMode == "Custom Count" and Machines.RainbowMade - (R0.MadeAtStart or 0) >= (R0.TargetCount or 5) then
                R0.Enabled = false
                R0.Status = string.format(L("%d 体受け取ったので止めました"), R0.TargetCount or 5)
                onUi(function() local fl = Aozora.Flags["AutoRainbow"] if fl then pcall(function() fl:Set(false) end) end end)
            end
            if ok and (n or 0) > 0 then
                Machines.Rainbow.Status = L("作業しました")
                if PetEquip.Enabled and PetEquip.EquipNow then
                    task.spawn(function() task.wait(0.5) pcall(PetEquip.EquipNow) end)
                end
            end
            nextRainbow = math.max(os.clock() + math.max(3, Machines.Rainbow.Interval or 10), Machines.Rainbow.RetryAt or 0)
        end
        task.wait(0.5)
    end
end)
end)

-- ------------------------------------------------------------------------
-- Auto Enchant (EnchantService)
--   ゲームのサーバー側 Auto Enchant を使う (欲しい結果が出るまでサーバーが回してくれる):
--     SetFilters({ 名前, ... }) → AutoStart({ PetId, Slot, Replace }) → AutoEvent { Kind = "Stop", Reason = "Matched" ... }
--     → Claim() で台からペットを戻す → 次のペット
--   回すには Enchant Machine (InteractionPoint "Enchant") に立つか、Auto Hatch 中である必要がある
-- ------------------------------------------------------------------------
run(function()
local E = Enchant

local function call(name, payload)
    local rf = E.Remotes[name]
    if not rf then return nil, "NoRemote" end
    local res = isolated(rf.InvokeServer, rf, payload)
    if type(res) == "table" and res.Success then return res end
    return nil, type(res) == "table" and tostring(res.Reason or "Unknown") or "Connection"
end
E.Call = call

local REASON_JP = {
    VisitEnchantMachine = L("Enchant Machine に立つか Auto Hatch 中である必要があります"),
    InsufficientGems = L("Gems が足りません"),
    GemShare = L("1 回の値段が Gems の 10% を超えています (サーバーの決まり)"),
    NoFilters = L("欲しいエンチャントを選んでください"),
    AutoRunning = L("別のペットで Auto Enchant が動いています"),
    ClaimFirst = L("台にペットが残っています"),
    ConfirmReplace = L("今のエンチャントを置き換える確認が必要です"),
    Reserved = L("このペットは取引中です"),
    Frozen = L("このペットは使えません"),
    UnknownPet = L("ペットが見つかりません"),
    InvalidSlot = L("このペットにはそのスロットがありません"),
    RateLimited = L("少し待ってください"),
}
E.ReasonText = function(r) return REASON_JP[r] or tostring(r) end

local function cfg() return Mod.EnchantConfig end

local function isProtected(name)
    local c = cfg()
    if c and c.IsProtected then
        local ok, v = pcall(c.IsProtected, name)
        if ok then return v end
    end
    return false
end

local function slotCount(pet)
    return (pet.Ultimate == true or pet.IsUltimate == true or pet.Enchant2 ~= nil) and 2 or 1
end

-- サーバーからの知らせ (1 回ごと / 止まった時)
run(function()
    local ev = E.Remotes.AutoEvent
    if not ev then return end
    track(ev.OnClientEvent:Connect(function(p)
        if type(p) ~= "table" then return end
        if p.Kind == "Roll" then
            E.Rolls = E.Rolls + 1
            E.LastRoll = p.Enchant
            E.LastEventAt = os.clock()
        elseif p.Kind == "Stop" then
            E.LastStop = p
            E.StopSeq = E.StopSeq + 1
        end
    end))
end)

-- やるペットとスロットの一覧
local function jobs()
    local data = getPlayerData()
    local pets = data and data.Pets
    local list = {}
    if not (pets and type(pets.Owned) == "table") then return list end
    local ids = {}
    if E.PetMode == "Selected Pet" then
        if E.SelectedPet then table.insert(ids, E.SelectedPet) end
    else
        for _, id in pairs(type(pets.Equipped) == "table" and pets.Equipped or {}) do table.insert(ids, id) end
    end
    for _, id in ipairs(ids) do
        local pet = pets.Owned[id]
        if type(pet) == "table" and pet.Frozen == nil then
            local slots = {}
            if E.Slot == "Slot 2" then slots = { 2 }
            elseif E.Slot == "Both" then slots = { 1, 2 }
            else slots = { 1 } end
            for _, slot in ipairs(slots) do
                if slot <= slotCount(pet) then
                    local current = slot == 2 and pet.Enchant2 or pet.Enchant
                    local key = tostring(id) .. "#" .. slot
                    if not E.Done[key] and not (current and E.Targets[current]) then
                        if current and isProtected(current) and not E.ReplaceRare then
                            E.Done[key] = "protected"
                        else
                            table.insert(list, { Id = id, Slot = slot, Name = pet.Name, Current = current, Key = key })
                        end
                    end
                end
            end
        end
    end
    return list
end
E.Jobs = jobs

local function targetList()
    local out = {}
    for name, on in pairs(E.Targets) do
        if on then table.insert(out, name) end
    end
    return out
end

-- 1 体ぶん: 戻り値 = 続けてよいか
local function runJob(job)
    local filters = targetList()
    if #filters == 0 then
        E.Status = L("欲しいエンチャントを選んでください")
        return false
    end
    call("Claim") -- 前の残りがあれば戻す (無ければ何もしない)
    local okF, errF = call("SetFilters", filters)
    if not okF then
        E.Status = L("フィルターを保存できません: ") .. E.ReasonText(errF)
        return false
    end
    local replace = (job.Current and isProtected(job.Current)) and job.Current or nil
    local seq = E.StopSeq
    local started, err = call("AutoStart", { PetId = job.Id, Slot = job.Slot, Replace = replace })
    if not started then
        E.Status = string.format(L("%s: 開始できません (%s)"), tostring(job.Name), E.ReasonText(err))
        if err == "GemShare" or err == "InsufficientGems" or err == "VisitEnchantMachine" then return false end
        E.Done[job.Key] = "failed"
        return true
    end
    E.Status = string.format(L("%s (スロット %d) を回しています..."), tostring(job.Name), job.Slot)
    E.LastEventAt = os.clock()
    local limit = os.clock() + math.max(1, E.MaxMinutes or 30) * 60
    while E.StopSeq == seq do
        if not (E.Enabled and scriptRunning) or os.clock() > limit then
            call("AutoStop")
            local wait = os.clock() + 5
            repeat task.wait(0.2) until E.StopSeq ~= seq or os.clock() > wait
            break
        end
        -- 何も届かない (切断など) → 止めて次へ
        if os.clock() - (E.LastEventAt or 0) > 60 then
            call("AutoStop")
            break
        end
        task.wait(0.25)
    end
    local stop = E.StopSeq ~= seq and E.LastStop or nil
    call("Claim")
    if not stop then return E.Enabled end
    local reason = stop.Reason
    if reason == "Matched" then
        E.Matched = E.Matched + 1
        E.Done[job.Key] = "matched"
        E.LastResult = string.format(L("%s → %s (%d 回)"), tostring(job.Name), tostring(stop.Enchant), tonumber(stop.Rolls) or 0)
        if Webhook and Webhook.Feature then
            local secret = false
            pcall(function() secret = cfg().Enchants[stop.Enchant].Secret == true end)
            Webhook:Feature("Enchant", {
                title = "🔮 " .. tostring(stop.Enchant),
                description = string.format(L("**%s** に付きました (スロット %d)  ·  %d 回"), tostring(job.Name), job.Slot, tonumber(stop.Rolls) or 0),
                color = 0xBF5AF2, pet = job.Name, rare = secret,
            })
        end
        return true
    elseif reason == "Protected" then
        E.Done[job.Key] = "protected"
        return true
    elseif reason == "PetGone" then
        E.Done[job.Key] = "gone"
        return true
    elseif reason == "Gems" or reason == "GemShare" then
        E.Status = reason == "Gems" and L("Gems が無くなったので止めました") or L("1 回の値段が Gems の 10% を超えたので止めました")
        return false
    end
    return E.Enabled
end

task.spawn(function()
    while scriptRunning do
        if E.Enabled and not Defense.Active and not E.Busy then
            local list = jobs()
            if #list == 0 then
                E.Status = next(E.Targets) and L("全部のペットが終わりました (欲しいエンチャント付き)") or L("欲しいエンチャントを選んでください")
                task.wait(3)
            elseif not Travel.Busy then
                E.Busy = true
                local useMachine = E.GoToMachine and not (E.SkipWhenHatching and Hatch.Enabled)
                local function work()
                    for _, job in ipairs(list) do
                        if not (E.Enabled and scriptRunning) then break end
                        if not runJob(job) then return false end
                        task.wait(0.5)
                    end
                    return true
                end
                local ok, keep, err
                if useMachine then
                    ok, keep, err = pcall(Machines.Visit, "Enchant", work, E.ReturnAfter)
                else
                    ok, keep = pcall(work)
                end
                E.Busy = false
                if not ok then E.Status = L("エラー: ") .. tostring(keep) end
                if ok and keep == nil and err ~= nil and err ~= "busy" then
                    -- マシンが見つからない等: 少し待ってからもう一度
                    E.Status = tostring(err)
                    task.wait(30)
                elseif not ok or keep == false then
                    -- 続けられない理由 (Gems 不足など) → しばらく待つ
                    task.wait(math.max(10, E.RetrySeconds or 60))
                end
            end
        end
        task.wait(1)
    end
end)
end)

-- ------------------------------------------------------------------------
-- Auto Honey Pot (HoneyPotService)
--   Craft(レシピ, 個数 1〜100) / Claim(スロット番号)。スロットは 3 つ、data.HoneyPot.Slots["1"..]
--   材料 (CloudPuff など) は島の動く敵 (Auto Break の Mob) から出る
--   マシン (Map1.HoneyPotMachine) から 25 studs 以内でないと使えない
-- ------------------------------------------------------------------------
run(function()
local H = Honey

local function call(name, ...)
    local rf = H.Remotes[name]
    if not rf then return nil, "NoRemote" end
    local res = isolated(rf.InvokeServer, rf, ...)
    if type(res) == "table" and res.Success then return res end
    return nil, type(res) == "table" and tostring(res.Error or "Unknown") or "Connection"
end

local ERR_JP = {
    MissingIngredients = L("材料が足りません"), SlotsFull = L("スロットが全部使われています"),
    TooFar = L("マシンから遠すぎます"), NotReady = L("まだできていません"), RateLimited = L("少し待ってください"),
}

local function cfg() return Mod.HoneyPotConfig end

local function owned(data, input)
    local n
    if input.Kind == "Boost" then
        n = data.Boosts and data.Boosts[input.Key]
    else
        n = data.Items and data.Items.Owned and data.Items.Owned[input.Key]
    end
    return type(n) == "number" and n or 0
end

local function maxCraftable(data, recipe)
    local n = (cfg() and cfg().MaxAmount) or 100
    for _, input in ipairs(recipe.Inputs or {}) do
        n = math.min(n, math.floor(owned(data, input) / math.max(1, input.Amount)))
    end
    return math.max(0, n)
end
H.MaxCraftable = maxCraftable

-- 選んだレシピを優先順に
local function recipeOrder()
    local c = cfg()
    local list = {}
    for _, r in ipairs(c and c.Recipes or {}) do
        if H.Recipes[r.Key] then table.insert(list, r) end
    end
    if H.Priority == "Longest First" then
        table.sort(list, function(a, b) return (a.Seconds or 0) > (b.Seconds or 0) end)
    elseif H.Priority == "Shortest First" then
        table.sort(list, function(a, b) return (a.Seconds or 0) < (b.Seconds or 0) end)
    end
    return list
end

-- 今の状態: できたスロット / 空きスロット
local function state()
    local data = getPlayerData()
    local c = cfg()
    if not (data and c) then return nil end
    local slots = type(data.HoneyPot) == "table" and type(data.HoneyPot.Slots) == "table" and data.HoneyPot.Slots or {}
    local now = Workspace:GetServerTimeNow()
    local ready, empty, busy = {}, {}, {}
    for i = 1, c.SlotCount or 3 do
        local s = slots[tostring(i)]
        if type(s) ~= "table" then
            table.insert(empty, i)
        else
            local done = math.clamp(math.floor((now - (s.StartedAt or now)) / math.max(1, s.Seconds or 1)), 0, s.Amount or 0)
            if done >= (s.Amount or 0) then
                table.insert(ready, i)
            else
                table.insert(busy, { Slot = i, Entry = s, Done = done, ReadyAt = (s.StartedAt or now) + (s.Amount or 0) * (s.Seconds or 0) })
            end
        end
    end
    return data, ready, empty, busy
end
H.State = state

local function nextRecipe(data)
    for _, r in ipairs(recipeOrder()) do
        if maxCraftable(data, r) >= math.max(1, H.MinAmount or 1) then return r end
    end
    return nil
end

local function round()
    local data, ready, empty = state()
    if not data then H.Status = L("HoneyPotConfig を読めません") return 0 end
    local claim = H.AutoClaim and #ready > 0
    local canCraft = #empty + (claim and #ready or 0) > 0 and nextRecipe(data) ~= nil
    if not claim and not canCraft then
        H.Status = #empty == 0 and #ready == 0 and L("3 つとも作っています") or L("材料が足りません")
        return 0
    end
    local n, err = Machines.Visit("Honey", function()
        local done = 0
        if claim then
            for _, slot in ipairs(ready) do
                local res, e = call("Claim", slot)
                if res then
                    done = done + 1
                    H.Claimed = H.Claimed + (tonumber(res.Amount) or 1)
                    local name = tostring(res.Key or "?")
                    pcall(function() name = cfg().Describe({ Kind = res.Kind, Key = res.Key }).Name or name end)
                    H.LastClaim = string.format("%s ×%d", name, tonumber(res.Amount) or 1)
                    if Webhook and Webhook.Feature then
                        Webhook:Feature("Honey", { title = "🍯 " .. H.LastClaim, color = 0xFFC83C, description = L("Honey Pot から受け取りました") })
                    end
                else
                    H.Status = L("受け取れません: ") .. (ERR_JP[e] or e)
                end
                task.wait(0.3)
            end
        end
        if H.AutoCraft then
            local d, _, emptyNow = state()
            for _, _slot in ipairs(emptyNow or {}) do
                local r = nextRecipe(d)
                if not r then break end
                local amount = math.min(maxCraftable(d, r), math.clamp(H.Amount or 100, 1, 100))
                local res, e = call("Craft", r.Key, amount)
                if res then
                    done = done + 1
                    H.Crafted = H.Crafted + 1
                else
                    H.Status = L("作れません: ") .. (ERR_JP[e] or e)
                    break
                end
                task.wait(0.4)
                d = getPlayerData() or d
            end
        end
        return done
    end, H.ReturnAfter)
    if n == nil and err ~= "busy" then H.Status = tostring(err) end
    return n or 0
end

task.spawn(function()
    local nextAt = 0
    while scriptRunning do
        if H.Enabled and os.clock() >= nextAt and not Travel.Busy and not Defense.Active then
            local ok, n = pcall(round)
            if not ok then H.Status = L("エラー: ") .. tostring(n) end
            if ok and (n or 0) > 0 then H.Status = string.format(L("作業しました (%d 件)"), n) end
            nextAt = os.clock() + math.max(5, H.Interval or 15)
        end
        task.wait(1)
    end
end)
end)

-- ------------------------------------------------------------------------
-- Auto Expedition (ExpeditionService)
--   ゲームのしくみ (ExpeditionMapConfig / ExpeditionFormula / ExpeditionVoyages):
--     ・マップ "StarterIsles" の島 (Green Meadows 1h → ... → Mystery Island 24h) にペットを最大 5 体送る
--     ・Send(マップ, 島, { ペットId... }) / 帰ってきたら Collect(枠) / 途中で戻す Recall(枠)
--     ・送っている間は data.Expeditions.Runs[枠] = { MapId, IslandId, Crew, StartedAt, ReadyAt }
--     ・前の島を終えると次の島が開く (data.Expeditions.Completed[島] = true)
--     ・クルーのレア度が高いほど報酬の確率が上がる (CrewBonus)。クルーは経験値ももらえる
-- ------------------------------------------------------------------------
-- 残り時間の表示 (1:02:03 / 4:05)
Machines.Clock = function(sec)
    sec = math.max(0, math.floor(tonumber(sec) or 0))
    if sec >= 3600 then return string.format("%d:%02d:%02d", math.floor(sec / 3600), math.floor(sec % 3600 / 60), sec % 60) end
    return string.format("%d:%02d", math.floor(sec / 60), sec % 60)
end
-- 「パッド / マシンに立っていない」系のエラーか (その時だけ移動してやり直す)
Machines.NeedsPad = function(err)
    local e = string.lower(tostring(err or ""))
    if e == "" or e == "noremote" then return false end
    for _, word in ipairs({ "pad", "far", "visit", "stand", "walk", "near", "range" }) do
        if string.find(e, word, 1, true) then return true end
    end
    return false
end
-- パッドのある島 (Machines.Visit が探す)
if Machines.Islands then
    -- Expedition のパッドの場所はゲームのデータに無いので、解放済みの島を順に回って探す (見つけたら覚えておく)
    Machines.Islands.ExpeditionsPad = { "Spawn", "Sky Island", "Autumn", "Mushroom", "Desert", "Crystal Cave", "Shadow Realm",
        "Volcano", "Heaven", "World 2 Spawn", "Prehistoric Island", "Ice Age" }
    Machines.Islands.Fusion = Machines.Islands.Fusion or { "Volcano" }
end

run(function()
local X = Extra.Expedition

local CREW_BONUS = { Basic = 3, Common = 3, Rare = 3, Epic = 4, Legendary = 5, Mythical = 6, Godly = 7 }
local function cfg() return Mod.ExpeditionMapConfig end
local function crewBonusOf(rarity)
    local c = cfg()
    local t = c and c.CrewBonus
    if type(t) == "table" and t[rarity] then return t[rarity] end
    if string.find(tostring(rarity or ""), "Secret", 1, true) then return 8 end
    return CREW_BONUS[rarity] or 3
end

local function call(name, ...)
    local rf = X.Remotes[name]
    if not rf then return nil, "NoRemote" end
    local res = isolated(rf.InvokeServer, rf, ...)
    if type(res) == "table" and res.Success == true then return res end
    return nil, type(res) == "table" and tostring(res.Error or res.Reason or "Failed") or "NoResponse"
end

-- マップと枠 ("StarterIsles" / "Regular")
local function mapInfo()
    local c = cfg()
    if not (c and type(c.Maps) == "table") then return "StarterIsles", "Regular", nil end
    local id = (type(c.Regions) == "table" and c.Regions[1]) or "StarterIsles"
    local map = c.Maps[id]
    return id, map and map.Slot or "Regular", map
end
X.MapInfo = mapInfo

local function islandState(data, mapId, island)
    local f = Mod.ExpeditionFormula
    if f and f.State then
        local ok, st = pcall(f.State, data, mapId, island)
        if ok then return st end
    end
    local done = data and type(data.Expeditions) == "table" and type(data.Expeditions.Completed) == "table" and data.Expeditions.Completed or {}
    if done[island.Id] then return "Done" end
    if island.Requires == nil or done[island.Requires] then return "Open" end
    return "Hidden"
end
X.IslandState = islandState

-- 送る島: 「Next」= まだ終えていない開いた島 (無ければ一番長い終えた島) / 「Selected」= 選んだ島
local function chooseIsland(data)
    local mapId, _, map = mapInfo()
    if not map then return nil end
    if X.IslandMode == "Selected" and X.Selected then
        for _, isl in ipairs(map.Islands) do
            if isl.Id == X.Selected then
                local st = islandState(data, mapId, isl)
                if st == "Open" or st == "Done" then return isl end
                return nil, isl.Name .. L(" はまだ開いていません")
            end
        end
    end
    local open, lastDone = nil, nil
    for _, isl in ipairs(map.Islands) do
        local st = islandState(data, mapId, isl)
        if st == "Open" and not open then open = isl end
        if st == "Done" then lastDone = isl end
    end
    return open or lastDone
end

-- クルー: レア度の高い順 (「Level Up」はまだ最大レベルでないペットを優先)
local function chooseCrew(data, size)
    local pets = data and data.Pets
    if not (pets and type(pets.Owned) == "table") then return {} end
    local equipped, busy = {}, {}
    for _, id in pairs(type(pets.Equipped) == "table" and pets.Equipped or {}) do equipped[id] = true end
    -- 他の枠で出かけているペットは使わない
    local runs = type(data.Expeditions) == "table" and type(data.Expeditions.Runs) == "table" and data.Expeditions.Runs or {}
    for _, run_ in pairs(runs) do
        for _, id in pairs(type(run_) == "table" and type(run_.Crew) == "table" and run_.Crew or {}) do busy[id] = true end
    end
    local list = {}
    for id, pet in pairs(pets.Owned) do
        if type(pet) == "table" and pet.Frozen == nil and not busy[id] and (X.UseEquipped or not equipped[id]) then
            local maxed = false
            if X.CrewMode == "Level Up" and Mod.ExpeditionFormula and Mod.ExpeditionFormula.IsMaxLevel then
                local ok, v = pcall(Mod.ExpeditionFormula.IsMaxLevel, pet)
                maxed = ok and v == true
            end
            table.insert(list, { Id = id, Bonus = crewBonusOf(pet.Rarity), Maxed = maxed, Level = tonumber(pet.Level) or 1 })
        end
    end
    table.sort(list, function(a, b)
        if a.Maxed ~= b.Maxed then return not a.Maxed end
        if a.Bonus ~= b.Bonus then return a.Bonus > b.Bonus end
        if a.Level ~= b.Level then return a.Level > b.Level end
        return tostring(a.Id) < tostring(b.Id)
    end)
    local crew = {}
    for i = 1, math.min(size, #list) do crew[i] = list[i].Id end
    return crew
end

-- パッドに立つ必要がある時は ExpeditionsPad へ行ってからもう一度
local function withPad(fn)
    -- パッドの上で操作する (数時間に 1 回なので、毎回行ってもほとんど邪魔にならない)
    if X.GoToPad then
        local res, err = Machines.Visit("ExpeditionsPad", fn, X.ReturnAfter)
        if res ~= nil or err ~= "busy" then return res, err end
        return nil, L("他の機能が移動中")
    end
    return fn()
end

X.Round = function()
    local data = getPlayerData()
    if not data then return 0 end
    local mapId, slot = mapInfo()
    local runs = type(data.Expeditions) == "table" and type(data.Expeditions.Runs) == "table" and data.Expeditions.Runs or {}
    local cur = runs[slot]
    local now = Workspace:GetServerTimeNow()
    if type(cur) == "table" then
        local left = (tonumber(cur.ReadyAt) or now) - now
        if left > 0 then
            X.Status = string.format(L("出かけています  ·  あと %s"), Machines.Clock and Machines.Clock(left) or tostring(math.floor(left)) .. "s")
            return 0
        end
        if not X.AutoCollect then X.Status = L("帰ってきました (受け取り待ち)") return 0 end
        local res, err = withPad(function() return call("Collect", slot) end)
        if not res then
            X.Status = L("受け取れません: ") .. tostring(err)
            return 0
        end
        X.Collected = X.Collected + 1
        local isl = Mod.ExpeditionFormula and Mod.ExpeditionFormula.FindIsland and isolated(Mod.ExpeditionFormula.FindIsland, cur.MapId or mapId, cur.IslandId)
        X.Last = isl and isl.Name or tostring(cur.IslandId)
        if Webhook and Webhook.Feature then
            Webhook:Feature("Expedition", { title = "⛵ " .. tostring(X.Last), color = 0x30B0C7, description = L("Expedition から帰ってきました") })
        end
        task.wait(0.6)
        data = getPlayerData() or data
    end
    if not X.AutoSend then
        X.Status = L("待機中")
        return 1
    end
    local island, why = chooseIsland(data)
    if not island then
        X.Status = why or L("送れる島がありません")
        return 0
    end
    local maxCrew = (cfg() and cfg().MaxCrew) or 5
    local crew = chooseCrew(data, math.clamp(X.CrewSize or maxCrew, 1, maxCrew))
    if #crew == 0 then
        X.Status = L("クルーにできるペットがいません")
        return 0
    end
    local res, err = withPad(function() return call("Send", mapId, island.Id, crew) end)
    if not res then
        X.Status = string.format(L("%s へ送れません: %s"), tostring(island.Name), tostring(err))
        return 0
    end
    X.Sent = X.Sent + 1
    X.Status = string.format(L("%s へ %d 体送りました"), tostring(island.Name), #crew)
    return 1
end

task.spawn(function()
    local nextAt = 0
    while scriptRunning do
        if X.Enabled and os.clock() >= nextAt and not Travel.Busy and not Defense.Active then
            local ok, n = pcall(X.Round)
            if not ok then X.Status = L("エラー: ") .. tostring(n) end
            nextAt = os.clock() + ((ok and (n or 0) > 0) and 5 or math.max(10, X.Interval or 30))
        end
        task.wait(1)
    end
end)
end)

-- ------------------------------------------------------------------------
-- Secret Fusion (FusionService)
--   シークレットのペットを 1〜4 体入れて、別のシークレットに変える (入れたペットは無くなる)
--   Start({ PetIds = {...}, Lucky = false }) → 時間がたったら Claim()。状態は data.Machines.Fusion.Slot
--   使えるペットは FusionPools.Eligible が決める (Volcano を解放していること)
-- ------------------------------------------------------------------------
run(function()
local F = Extra.Fusion

local function call(name, ...)
    local rf = F.Remotes[name]
    if not rf then return nil, "NoRemote" end
    local res = isolated(rf.InvokeServer, rf, ...)
    if type(res) == "table" and res.Success == true then return res end
    return nil, type(res) == "table" and tostring(res.Reason or res.Error or "Failed") or "NoResponse"
end

F.State = function()
    local data = getPlayerData()
    local m = data and type(data.Machines) == "table" and data.Machines.Fusion
    return type(m) == "table" and m or {}, data
end

-- 入れてよいシークレット (価値が低い順)。鍵付き・装備中・サイン入り・シリアル付き・エンチャント付きは使わない
F.Candidates = function(data)
    local pets = data and data.Pets
    local out = {}
    local pools, odds = Mod.FusionPools, Mod.FusionOdds
    if not (pets and type(pets.Owned) == "table" and pools and pools.Eligible) then return out end
    local equipped = {}
    for _, id in pairs(type(pets.Equipped) == "table" and pets.Equipped or {}) do equipped[id] = true end
    local scales = {}
    pcall(function() scales = pools.Scales(data) or {} end)
    local count = {}
    for id, pet in pairs(pets.Owned) do
        local ok, eligible = pcall(pools.Eligible, pet)
        if ok and eligible == true and pet.Locked ~= true and (F.UseEquipped or not equipped[id])
            and pet.Signature == nil and type(pet.Serial) ~= "number"
            and (F.UseEnchanted or (pet.Enchant == nil and pet.Enchant2 == nil)) then
            local fuel = 0
            pcall(function() fuel = odds.PetFuel(pet, pools.OneIn(pet.Name), scales[pet.Name]) or 0 end)
            table.insert(out, { Id = id, Name = pet.Name, Fuel = fuel })
            count[pet.Name] = (count[pet.Name] or 0) + 1
        end
    end
    table.sort(out, function(a, b)
        if a.Fuel ~= b.Fuel then return a.Fuel < b.Fuel end
        return tostring(a.Id) < tostring(b.Id)
    end)
    -- 各種類 1 体は残す
    if F.KeepOne then
        local kept, filtered = {}, {}
        for i = #out, 1, -1 do -- 価値が高いものを残す
            local p = out[i]
            if not kept[p.Name] then kept[p.Name] = true else table.insert(filtered, 1, p) end
        end
        out = filtered
    end
    return out
end

local function withPad(fn)
    local res, err = fn()
    if res or not F.GoToMachine or not Machines.NeedsPad(err) then return res, err end
    local r2, e2 = Machines.Visit("Fusion", fn, F.ReturnAfter)
    if r2 == nil and e2 == "busy" then return nil, err end
    return r2, e2 or err
end

F.Round = function()
    local st, data = F.State()
    if not data then return 0 end
    local slot = st.Slot
    local now = Workspace:GetServerTimeNow()
    if type(slot) == "table" then
        local left = (tonumber(slot.EndTime) or now) - now
        if left > 0 then
            F.Status = string.format(L("合成中  ·  あと %s"), Machines.Clock and Machines.Clock(left) or tostring(math.floor(left)) .. "s")
            return 0
        end
        if not F.AutoClaim then F.Status = L("できあがり (受け取り待ち)") return 0 end
        local res, err = withPad(function() return call("Claim") end)
        if not res then F.Status = L("受け取れません: ") .. tostring(err) return 0 end
        F.Claimed = F.Claimed + 1
        local pet = type(res.Pet) == "table" and res.Pet or nil
        F.Last = pet and tostring(pet.Name) or "?"
        if Webhook and Webhook.Feature then
            Webhook:Feature("Fusion", { title = "🧬 " .. tostring(F.Last), color = 0xFF375F, description = L("Secret Fusion で受け取りました"),
                pet = pet and pet.Name or nil, tier = pet and pet.Tier or nil, rare = true })
        end
        task.wait(0.6)
        st, data = F.State()
        if type(st.Slot) == "table" then return 1 end
    end
    if not F.AutoStart then
        F.Status = L("待機中 (Auto Fuse は OFF)")
        return 0
    end
    local cand = F.Candidates(data)
    local need = math.clamp(F.Inputs or 4, 1, 4)
    if #cand < need then
        F.Status = string.format(L("入れられるシークレットが %d/%d 体"), #cand, need)
        return 0
    end
    local ids = {}
    for i = 1, need do ids[i] = cand[i].Id end
    local res, err = withPad(function() return call("Start", { PetIds = ids, Lucky = false }) end)
    if not res then F.Status = L("始められません: ") .. tostring(err) return 0 end
    F.Started = F.Started + 1
    F.Status = string.format(L("%d 体で合成を始めました"), need)
    return 1
end

task.spawn(function()
    local nextAt = 0
    while scriptRunning do
        if (F.AutoClaim or F.AutoStart) and F.Enabled and os.clock() >= nextAt and not Travel.Busy and not Defense.Active then
            local ok, n = pcall(F.Round)
            if not ok then F.Status = L("エラー: ") .. tostring(n) end
            nextAt = os.clock() + ((ok and (n or 0) > 0) and 5 or math.max(10, F.Interval or 30))
        end
        task.wait(1)
    end
end)
end)

-- ------------------------------------------------------------------------
-- Shiny Stars (ShinyStarService)
--   島に隠れている星 (タグ "ShinyStar"、属性 ShinyStarId / ShinyStarCenter)。22 studs 以内で Collect(Id)
--   拾った星は data.ShinyStars.Found[Id] = true。全部集めると Shiny の確率が上がる
-- ------------------------------------------------------------------------
run(function()
local S = Extra.Stars

local function cfg() return Mod.ShinyStarConfig end
local function found(data, id)
    local st = data and type(data.ShinyStars) == "table" and data.ShinyStars
    return type(st) == "table" and type(st.Found) == "table" and st.Found[id] == true
end

-- 今見えている、まだ拾っていない星
local function visibleStars(data)
    local c = cfg()
    local tag = c and c.Tag or "ShinyStar"
    local idAttr = c and c.IdAttribute or "ShinyStarId"
    local centerAttr = c and c.CenterAttribute or "ShinyStarCenter"
    local list = {}
    for _, inst in ipairs(CollectionService:GetTagged(tag)) do
        if inst:IsDescendantOf(Workspace) then
            local id, center = inst:GetAttribute(idAttr), inst:GetAttribute(centerAttr)
            if type(id) == "string" and typeof(center) == "Vector3" and not found(data, id) and (S.Failed[id] or 0) < os.clock() and not World.BlockedAt(center) then
                table.insert(list, { Id = id, Center = center })
            end
        end
    end
    return list
end

S.Counts = function()
    local data = getPlayerData()
    local c = cfg()
    local total, have = 0, 0
    if c and type(c.Stars) == "table" then
        local here = World.Key(data)
        for _, star in ipairs(c.Stars) do
            if (star.World or "Main") == here then
                total = total + 1
                if found(data, star.Id) then have = have + 1 end
            end
        end
    end
    return have, total
end

local function collectVisible()
    local data = getPlayerData()
    local n = 0
    for _, star in ipairs(visibleStars(data)) do
        if not (S.Enabled and scriptRunning) then break end
        local hrp = getHRP()
        local char = LocalPlayer.Character
        if not (hrp and char) then break end
        char:PivotTo(CFrame.new(star.Center + Vector3.new(0, 2, 0)))
        hrp.AssemblyLinearVelocity = Vector3.zero
        task.wait(0.35)
        local rf = S.Remote
        local res = rf and isolated(rf.InvokeServer, rf, star.Id)
        if type(res) == "table" and res.Success ~= false and res.Reason == nil then
            n = n + 1
            S.Collected = S.Collected + 1
        else
            S.Failed[star.Id] = os.clock() + 120
            S.Status = L("拾えませんでした: ") .. tostring(type(res) == "table" and res.Reason or L("応答なし"))
        end
        task.wait(0.3)
    end
    restoreCharacterCollisions()
    return n
end

S.Round = function()
    local have, total = S.Counts()
    if total > 0 and have >= total then
        S.Status = string.format(L("この世界の星は全部集めました (%d/%d)"), have, total)
        return 0
    end
    local hrp = getHRP()
    if not hrp then return 0 end
    local back = hrp.CFrame
    Travel.Busy = true
    local ok, n = pcall(function()
        local got = collectVisible()
        -- 見えていない星を探して島を回る
        if S.SearchIslands then
            for _, island in ipairs(getUnlockedIslandsList()) do
                if not (S.Enabled and scriptRunning) then break end
                local cf = getIslandLandingCFrame(island)
                if cf then
                    local char = LocalPlayer.Character
                    pcall(function() LocalPlayer:RequestStreamAroundAsync(cf.Position, 3) end)
                    if char then char:PivotTo(cf) end
                    task.wait(1.5)
                    got = got + collectVisible()
                end
            end
        end
        return got
    end)
    if S.ReturnAfter then
        local char = LocalPlayer.Character
        if char then char:PivotTo(back) end
        restoreCharacterCollisions()
    end
    Travel.Busy = false
    if not ok then S.Status = L("エラー: ") .. tostring(n) return 0 end
    have, total = S.Counts()
    S.Status = string.format(L("%d 個拾いました  ·  %d/%d"), n, have, total)
    return n
end

task.spawn(function()
    local nextAt = 0
    while scriptRunning do
        if S.Enabled and os.clock() >= nextAt and not Travel.Busy and not Defense.Active then
            pcall(S.Round)
            nextAt = os.clock() + math.max(60, S.Interval or 300)
        end
        task.wait(1)
    end
end)
end)

-- ------------------------------------------------------------------------
-- Lucky Ducky (LuckyDuckyService)
--   アヒルが出てきたら (RE.Spawn) Claim(Id) で受け取る
-- ------------------------------------------------------------------------
run(function()
local D = Extra.Ducky
local ev = D.Spawn
if not ev then return end
-- アヒルはゲームが「そろそろ離れそう」と判断した時 (Nudge) か、20〜30 分おきに出てくる。
-- 15 分 (NudgeCooldown) おきにゲームと同じ Nudge を送って呼ぶ。プレイ時間が合計 1 時間未満だと出ない
task.spawn(function()
    task.wait(30)
    while scriptRunning do
        if D.Enabled and D.Nudge then
            local data = getPlayerData()
            local played = data and type(data.Meta) == "table" and tonumber(data.Meta.Playtime) or 0
            if played < 3600 then
                D.Status = string.format(L("プレイ時間が合計 1 時間になると出てきます (あと %d 分)"), math.ceil((3600 - played) / 60))
            elseif os.clock() - (D.LastNudge or 0) >= 905 then
                D.LastNudge = os.clock()
                local rf = D.Nudge
                pcall(function() isolated(rf.InvokeServer, rf, "Lull", { Signs = { "Lull", "Stall", "Away" }, Score = 72 }) end)
                D.Status = L("アヒルを呼びました (出てきたら自動で受け取ります)")
            end
        end
        task.wait(10)
    end
end)
track(ev.OnClientEvent:Connect(function(p)
    if type(p) == "table" and p.Id ~= nil then D.Seen = (D.Seen or 0) + 1 end
    if not D.Enabled or type(p) ~= "table" or p.Id == nil then return end
    task.spawn(function()
        task.wait(0.6 + math.random() * 0.8) -- 出た瞬間ではなく、人が押すくらいの間をあける
        local rf = D.Remote
        local res = rf and isolated(rf.InvokeServer, rf, p.Id)
        if type(res) == "table" and res.Success == true then
            D.Claimed = D.Claimed + 1
            D.Status = L("受け取りました")
        else
            D.Status = L("受け取れません: ") .. tostring(type(res) == "table" and res.Reason or L("応答なし"))
        end
    end)
end))
end)

-- ------------------------------------------------------------------------
-- Auto Island Unlocker
--   ・World 1 の島: IslandService.RE.IslandUnlockRequested { Action = "Purchase", Island = 名前 } (値段は Coins)
--   ・World 2 の島: TimeRiftIslandService.RE.IslandUnlockRequested (値段は Rift Coins)
--   ・World 2 (Time Rift) そのもの: TimeRiftService.RE.UnlockRequested () (Heaven の後、Coins)
--   結果は IslandUnlockResult / UnlockResult で届く。順番は IslandConfig / RiftIslandConfig の Order
-- ------------------------------------------------------------------------
run(function()
local I = Extra.Islands

local FALLBACK = {
    { "Sky Island", 1, 5e6 }, { "Autumn", 2, 1e9 }, { "Mushroom", 3, 8e11 }, { "Desert", 4, 4.5e13 },
    { "Crystal Cave", 5, 5.9e14 }, { "Shadow Realm", 6, 1.9e16 }, { "Volcano", 7, 1.75e17 }, { "Heaven", 8, 2.5e18 },
}

-- 解放する順番の一覧 (World 1 の島 → World 2 → World 2 の島)
I.List = function()
    local list = {}
    local ic = Mod.IslandConfig
    if ic and type(ic.Islands) == "table" then
        for name, v in pairs(ic.Islands) do
            if type(v) == "table" and tonumber(v.Order) and tonumber(v.Price) then
                table.insert(list, { Name = name, Order = tonumber(v.Order), Price = tonumber(v.Price), Kind = "Island" })
            end
        end
    end
    if #list == 0 then
        for _, f in ipairs(FALLBACK) do table.insert(list, { Name = f[1], Order = f[2], Price = f[3], Kind = "Island" }) end
    end
    table.sort(list, function(a, b) return a.Order < b.Order end)
    local world = World.Cfg("TimeRift")
    local unlock = type(world) == "table" and world.Unlock
    table.insert(list, { Name = "Time Rift", Order = 100, Price = unlock and tonumber(unlock.Price) or 2e19, Kind = "World",
        Needs = unlock and unlock.Island or "Heaven" })
    local rift = {}
    local rc = Mod.RiftIslandConfig
    for name, v in pairs(rc and type(rc.Islands) == "table" and rc.Islands or {}) do
        if type(v) == "table" and tonumber(v.Price) then
            table.insert(rift, { Name = name, Order = 100 + (tonumber(v.Order) or 9), Price = tonumber(v.Price), Kind = "Rift" })
        end
    end
    table.sort(rift, function(a, b) return a.Order < b.Order end)
    for _, r in ipairs(rift) do table.insert(list, r) end
    return list
end

local function isUnlocked(data, entry)
    if entry.Kind == "World" then return World.IsUnlocked("TimeRift", data) end
    local map = data and type(data.Progression) == "table" and data.Progression.UnlockedIslands
    return type(map) == "table" and map[entry.Name] == true
end
I.IsUnlocked = isUnlocked

local function balance(data, entry)
    local cur = data and data.Currencies
    if entry.Kind == "Rift" then return World.Read(cur, "RiftCoins"), "Rift Coins" end
    return World.Read(cur, "Coins"), "Coins"
end
I.Balance = balance

-- 次に解放する物 (無ければ nil, 理由)
I.Next = function(data)
    for _, entry in ipairs(I.List()) do
        if not isUnlocked(data, entry) then
            if entry.Kind == "World" and not I.World then return nil, L("World 2 (Time Rift) の解放は OFF") end
            if entry.Kind == "Rift" and not I.Rift then return nil, L("World 2 の島の解放は OFF") end
            return entry
        end
    end
    return nil, L("全部解放済み")
end

-- 結果の知らせ
local function onResult(p)
    if type(p) ~= "table" then return end
    I.LastResult = p
    I.ResultSeq = I.ResultSeq + 1
end
for _, ev in ipairs({ I.Remotes.Result, I.Remotes.RiftResult, I.Remotes.WorldResult }) do
    if ev then track(ev.OnClientEvent:Connect(onResult)) end
end

local function fire(entry)
    if entry.Kind == "World" then
        local re = I.Remotes.World
        if not re then return false end
        return pcall(function() re:FireServer() end)
    end
    local re = entry.Kind == "Rift" and I.Remotes.Rift or I.Remotes.Island
    if not re then return false end
    return pcall(function() re:FireServer({ Action = "Purchase", Island = entry.Name }) end)
end

-- ---- ポータルまで Tween で移動して解放する (ゲームと同じ流れ) -----------------------
--   1. 島のポータル (Portals.Portals / NextPortals の中の Model の "Portal") に触れる
--   2. サーバーが IslandPortalEncountered { Action = "Purchase", Island } を送ってくる
--   3. その時に IslandUnlockRequested { Action = "Purchase", Island } を送る (ゲームの確認ボタンと同じ)
--   ポータルに触れていない時の購入はサーバーに断られやすいので、この順番を守る

-- サーバーからの「ポータルに触れた」の知らせ
local function onEncounter(p)
    if type(p) ~= "table" then return end
    I.LastEnc = p
    I.EncSeq = I.EncSeq + 1
end
for _, ev in ipairs({ I.Remotes.Encounter, I.Remotes.RiftEncounter }) do
    if ev then track(ev.OnClientEvent:Connect(onEncounter)) end
end

-- 1 回送って、解放されたか / 断られたかを待つ
local function tryOnce(entry)
    local seq = I.ResultSeq
    local before = getPlayerData()
    if not fire(entry) then return false, L("送れませんでした") end
    local deadline = os.clock() + 4
    repeat
        task.wait(0.2)
        if isUnlocked(getPlayerData() or before, entry) then return true end
    until I.ResultSeq ~= seq or os.clock() > deadline
    if isUnlocked(getPlayerData() or before, entry) then return true end
    local r = I.ResultSeq ~= seq and I.LastResult or nil
    if r and r.Success == true then return true end
    return false, r and tostring(r.Reason or r.Action or "Failed") or L("応答なし")
end

-- 島のポータルの "Portal" (触る所)
local function portalPart(entry)
    local portalName = entry.Name
    if entry.Kind == "Rift" then
        local v = Mod.RiftIslandConfig and Mod.RiftIslandConfig.Islands and Mod.RiftIslandConfig.Islands[entry.Name]
        if type(v) == "table" and v.PortalName then portalName = v.PortalName end
    else
        local v = Mod.IslandConfig and Mod.IslandConfig.Islands and Mod.IslandConfig.Islands[entry.Name]
        if type(v) == "table" and v.PortalName then portalName = v.PortalName end
    end
    local folders = {}
    if entry.Kind == "Rift" then
        local w2 = Workspace:FindFirstChild("World2")
        local hub = w2 and w2:FindFirstChild("World 2 Spawn")
        hub = hub and hub:FindFirstChild("Future")
        hub = hub and hub:FindFirstChild("PortalPlatforms")
        if hub then table.insert(folders, { hub, portalName }) end
        local nxt = w2 and w2:FindFirstChild("NextPortals")
        if nxt then table.insert(folders, { nxt, entry.Name }) end
    else
        local root = Workspace:FindFirstChild("Portals")
        local hub = root and root:FindFirstChild("Portals")
        if hub then table.insert(folders, { hub, portalName }) end
        local nxt = Workspace:FindFirstChild("NextPortals")
        if nxt then table.insert(folders, { nxt, entry.Name }) end
    end
    local hrp = getHRP()
    local best, bestDist = nil, math.huge
    for _, pair in ipairs(folders) do
        local model = pair[1]:FindFirstChild(pair[2])
        local part = model and model:FindFirstChild("Portal")
        if part and part:IsA("BasePart") then
            local d = hrp and (hrp.Position - part.Position).Magnitude or 0
            if d < bestDist then best, bestDist = part, d end
        end
    end
    return best
end
I.PortalPart = portalPart

-- Tween で移動 (壁を抜けて、落ちないように)
local function tweenMove(cf, speed)
    local char = LocalPlayer.Character
    local hrp = getHRP()
    if not (char and hrp) then return false end
    if currentTween then pcall(function() currentTween:Cancel() end) currentTween = nil end
    local dist = (hrp.Position - cf.Position).Magnitude
    local t = math.max(0.05, dist / math.max(20, speed or 80))
    local tw = TweenService:Create(hrp, TweenInfo.new(t, Enum.EasingStyle.Linear), { CFrame = cf })
    local noclip = RunService.Stepped:Connect(function()
        for _, p in ipairs(char:GetDescendants()) do
            if p:IsA("BasePart") then p.CanCollide = false end
        end
        hrp.AssemblyLinearVelocity = Vector3.zero
    end)
    local done = false
    local conn = tw.Completed:Connect(function() done = true end)
    tw:Play()
    local deadline = os.clock() + t + 3
    while not done and os.clock() < deadline and scriptRunning do task.wait() end
    conn:Disconnect()
    noclip:Disconnect()
    if not done then pcall(function() tw:Cancel() end) end
    restoreCharacterCollisions()
    return done
end
I.TweenMove = tweenMove

-- 開いたままのゲームの確認画面 (Purchase / Travel) を閉じる
local function closeDialog()
    pcall(function()
        local mc = isolated(require, ReplicatedStorage.Controllers.UI.MessageController)
        isolated(mc.Cancel, mc)
    end)
end

local function walkUnlock(entry)
    local hrp = getHRP()
    if not hrp then return false, L("キャラクターがいません") end
    local back = hrp.CFrame
    Travel.Busy = true
    local ok, a, b = pcall(function()
        local part = portalPart(entry)
        if not part then
            -- ポータルが読み込まれていない → ポータルが並ぶスポーンへ行って探す
            local hub = entry.Kind == "Rift" and "World 2 Spawn" or "Spawn"
            local cf = getIslandLandingCFrame(hub)
            if cf then
                if I.TweenAll then tweenMove(cf, I.TweenSpeed) else
                    local char = LocalPlayer.Character
                    pcall(function() LocalPlayer:RequestStreamAroundAsync(cf.Position, 3) end)
                    if char then char:PivotTo(cf) end
                end
            end
            local deadline = os.clock() + 5
            repeat task.wait(0.25) part = portalPart(entry) until part or os.clock() > deadline
        end
        if not part then return false, L("ポータルが見つかりません") end
        -- 遠い時は近く (ポータルの手前 25 studs) までテレポートしてから、最後は Tween で歩くように入る
        local look = part.CFrame.LookVector * Vector3.new(1, 0, 1)
        look = look.Magnitude > 0.1 and look.Unit or Vector3.new(0, 0, 1)
        local front = part.Position + look * 25 + Vector3.new(0, 2, 0)
        local cur = getHRP()
        if cur and (cur.Position - front).Magnitude > 300 and not I.TweenAll then
            local char = LocalPlayer.Character
            pcall(function() LocalPlayer:RequestStreamAroundAsync(front, 3) end)
            if char then char:PivotTo(CFrame.new(front, part.Position)) end
            task.wait(0.3)
        else
            tweenMove(CFrame.new(front, part.Position), I.TweenSpeed)
        end
        local seq = I.EncSeq
        local function encounter()
            local e = I.LastEnc
            if I.EncSeq ~= seq and type(e) == "table" and e.Island == entry.Name then return e end
            return nil
        end
        -- ポータルの中へ入って、少し出入りしながらサーバーの知らせを待つ
        tweenMove(CFrame.new(part.Position, part.Position - look), I.TweenSpeed)
        local enc = nil
        for i = 1, 8 do
            enc = encounter()
            if enc then break end
            local off = (i % 2 == 0) and 3 or -3
            tweenMove(CFrame.new(part.Position + look * off, part.Position), math.max(30, (I.TweenSpeed or 80) / 2))
            task.wait(0.35)
        end
        if enc and enc.Action == "Travel" then return true, "already" end
        if enc and enc.Action == "Blocked" then return false, tostring(enc.Reason or L("前の島が必要です")) end
        -- 知らせが来た (Purchase) / 来なかった → どちらでもポータルの上で購入を送る
        local good, err = tryOnce(entry)
        return good, err
    end)
    closeDialog()
    if I.ReturnAfter then
        local char = LocalPlayer.Character
        if char then char:PivotTo(back) end
    end
    restoreCharacterCollisions()
    Travel.Busy = false
    if not ok then return false, tostring(a) end
    return a, b
end

-- ---- 雲を登って島に入る (お金を払わない方の解放) ------------------------------------
--   ゲームの島は、ポータルを買う以外に「雲を登って島に入る」と解放される (IslandUnlockResult の Action = "WalkIn")。
--   島ごとの登り口 (From) と着地点 (Position) は IslandLandings / RiftIslandConfig.Landing にある。
--   島に入ったかどうかは IslandRegions (workspace.IslandParts の島の名前の Part の上) で判定される。
--   → 登り口へ行き、ジャンプで登るくらいの速さで着地点まで Tween し、島の上に立って待つ
local function landingOf(entry)
    if entry.Kind == "Rift" then
        local v = Mod.RiftIslandConfig and Mod.RiftIslandConfig.Islands and Mod.RiftIslandConfig.Islands[entry.Name]
        return type(v) == "table" and v.Landing or nil
    end
    local v = Mod.IslandLandings and Mod.IslandLandings[entry.Name]
    if type(v) == "table" then return v end
    if IslandLandingPositions[entry.Name] then return { Position = IslandLandingPositions[entry.Name] } end
    return nil
end

local function climbUnlock(entry)
    local land = landingOf(entry)
    if not (land and typeof(land.Position) == "Vector3") then return false, L("着地点が分かりません") end
    local from = typeof(land.From) == "Vector3" and land.From or (land.Position - Vector3.new(0, 90, 0))
    local hrp = getHRP()
    if not hrp then return false, L("キャラクターがいません") end
    local back = hrp.CFrame
    Travel.Busy = true
    local ok, a, b = pcall(function()
        -- 1. 雲の登り口 (From) へ。遠い時はテレポート、近い時は Tween
        local cur = getHRP()
        local fromCF = CFrame.new(from + Vector3.new(0, 3, 0))
        if cur and (cur.Position - from).Magnitude > 400 and not I.TweenAll then
            local char = LocalPlayer.Character
            pcall(function() LocalPlayer:RequestStreamAroundAsync(from, 3) end)
            if char then char:PivotTo(fromCF) end
            task.wait(0.6)
        else
            tweenMove(fromCF, I.TweenSpeed)
        end
        pcall(function() LocalPlayer:RequestStreamAroundAsync(land.Position, 3) end)
        -- 2. ジャンプで登るくらいの速さで、上の島の着地点まで Tween
        local top = land.Position + Vector3.new(0, 4, 0)
        local mid = Vector3.new(from.X, (from.Y + top.Y) / 2, from.Z):Lerp(Vector3.new(top.X, (from.Y + top.Y) / 2, top.Z), 0.5)
        tweenMove(CFrame.new(mid), I.ClimbSpeed)
        tweenMove(CFrame.new(top), I.ClimbSpeed)
        -- 3. 島の上に立って、サーバーが「入った」と判定するのを待つ (少し歩く)
        restoreCharacterCollisions()
        task.wait(0.5)
        local re = entry.Kind == "Rift" and I.Remotes.Rift or I.Remotes.Island
        if re then pcall(function() re:FireServer({ Action = "Recheck", Island = entry.Name }) end) end
        local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
        local deadline = os.clock() + 8
        local step = 0
        while os.clock() < deadline do
            if isUnlocked(getPlayerData(), entry) then return true end
            step = step + 1
            if hum and step % 4 == 1 then
                local ang = step * 1.3
                pcall(function() hum:MoveTo(land.Position + Vector3.new(math.cos(ang) * 8, 0, math.sin(ang) * 8)) end)
            end
            task.wait(0.25)
        end
        if isUnlocked(getPlayerData(), entry) then return true end
        local r = I.LastResult
        return false, (type(r) == "table" and r.Island == entry.Name and r.Reason) and tostring(r.Reason) or L("島に入ったと判定されませんでした")
    end)
    if I.ReturnAfter then
        local char = LocalPlayer.Character
        if char then char:PivotTo(back) end
    end
    restoreCharacterCollisions()
    Travel.Busy = false
    if not ok then return false, tostring(a) end
    return a, b
end

I.Round = function()
    local data = getPlayerData()
    if not data then return 0 end
    local entry, why = I.Next(data)
    if not entry then I.Status = why return 0 end
    if World.Guard and entry.Kind == "Rift" and World.Key(data) ~= "TimeRift" then
        I.Status = string.format(L("次: %s (World 2 の島。Time Rift にいる時に解放します)"), entry.Name)
        return 0
    end
    if World.Guard and entry.Kind == "Island" and World.Key(data) ~= "Main" then
        I.Status = string.format(L("次: %s (World 1 の島。World 1 にいる時に解放します)"), entry.Name)
        return 0
    end
    if entry.Kind == "World" and entry.Needs then
        local map = data.Progression and data.Progression.UnlockedIslands
        if not (type(map) == "table" and map[entry.Needs] == true) then
            I.Status = string.format(L("Time Rift には %s の解放が必要"), entry.Needs)
            return 0
        end
    end
    -- 雲を登る方法はお金がいらない (Time Rift の世界だけはお金で解放)
    local climb = I.Method == "Climb" and entry.Kind ~= "World"
    if not climb then
        local have, unit = balance(data, entry)
        local need = entry.Price + (I.Reserve or 0)
        if have < need then
            I.Status = string.format(L("次: %s  ·  あと %s %s"), entry.Name, formatNumber(need - have), unit)
            return 0
        end
    end
    if Travel.Busy then return 0 end
    local ok, err
    if climb then
        I.Status = string.format(L("%s へ雲を登っています..."), entry.Name)
        ok, err = climbUnlock(entry)
    elseif entry.Kind == "World" or I.Method == "Direct" then
        ok, err = tryOnce(entry)
    else
        I.Status = string.format(L("%s のポータルへ向かっています..."), entry.Name)
        ok, err = walkUnlock(entry)
    end
    if ok then
        I.Unlocked = I.Unlocked + 1
        I.Last = entry.Name
        I.Status = string.format(L("%s を解放しました"), entry.Name)
        notify({ Title = "Island Unlocker", Content = entry.Name .. L(" を解放しました"), Type = "Success", Duration = 3 })
        if Webhook and Webhook.Feature then
            Webhook:Feature("Island", { title = "🏝️ " .. entry.Name, color = 0x34C759, description = L("Auto Island Unlocker で解放しました") })
        end
        return 1
    end
    I.Status = string.format(L("%s を解放できません: %s"), entry.Name, tostring(err))
    return -1
end

task.spawn(function()
    local nextAt = 0
    while scriptRunning do
        if I.Enabled and os.clock() >= nextAt and not Defense.Active then
            local ok, n = pcall(I.Round)
            if not ok then I.Status = L("エラー: ") .. tostring(n) end
            nextAt = os.clock() + ((ok and n == 1) and 2 or (ok and n == -1) and 20 or math.max(2, I.Interval or 5))
        end
        task.wait(0.5)
    end
end)
end)

-- ------------------------------------------------------------------------
-- Auto Dig Minigame Helpers & Worker Loop
-- ------------------------------------------------------------------------
run(function()
local function getDigSite()
    local ts2 = Workspace:FindFirstChild("Ts2Islands")
    local autumn = ts2 and ts2:FindFirstChild("Autumn")
    if autumn then
        local site = autumn:FindFirstChild("Digsite")
        if site then return site end
    end
    if Dig.World and Dig.World.GetSite then
        local s = isolated(Dig.World.GetSite)
        if s then return s end
    end
    return nil
end

local function getDigZone()
    local site = getDigSite()
    if not site then return nil end
    local zone = site:FindFirstChild("DigZone")
    if zone and zone:IsA("BasePart") then
        return zone
    end
    if Dig.World and Dig.World.Ensure then
        isolated(Dig.World.Ensure)
        zone = site:FindFirstChild("DigZone")
        if zone and zone:IsA("BasePart") then
            return zone
        end
    end
    local path = site:FindFirstChild("Path")
    if path and path:IsA("BasePart") then
        return path
    end
    return nil
end

Dig.IsAtSite = function()
    local char = LocalPlayer.Character
    local hrp = getHRP()
    if not char or not hrp then return false end
    local zone = getDigZone()
    if not zone then return false end
    if Dig.World and Dig.World.Contains then
        local res = isolated(Dig.World.Contains, zone, char)
        if res ~= nil then return res end
    end
    local rel = zone.CFrame:PointToObjectSpace(hrp.Position)
    return math.abs(rel.X) <= zone.Size.X / 2 and math.abs(rel.Z) <= zone.Size.Z / 2 and rel.Y >= -1 and rel.Y <= 9
end

Dig.Teleport = function()
    local hrp = getHRP()
    if not hrp then return false end

    if Dig.IsAtSite() then
        return true
    end

    local zone = getDigZone()
    local autumnLanding = IslandLandingPositions["Autumn"] or Vector3.new(-38.8, 871.3, -1727.8)

    if not zone then
        if Workspace.StreamingEnabled then
            pcall(function()
                LocalPlayer:RequestStreamAroundAsync(autumnLanding)
            end)
        end
        hrp.CFrame = CFrame.new(autumnLanding + Vector3.new(0, 5, 0))
        task.wait(0.5)
        zone = getDigZone()
    end

    if zone then
        local targetCF = zone.CFrame * CFrame.new(0, 3, 0)
        hrp.CFrame = targetCF
        if hrp.AssemblyLinearVelocity then
            hrp.AssemblyLinearVelocity = Vector3.zero
        end
        task.wait(0.2)
        restoreCharacterCollisions()
        return Dig.IsAtSite()
    end

    return false
end

Dig.GetAllowance = function()
    local data = getPlayerData()
    local digData = data and data.Digging
    if not digData then
        return 10, 0
    end
    if Dig.Config and Dig.Config.Allowance then
        local left, cd = isolated(Dig.Config.Allowance, digData, os.time())
        if left ~= nil then
            return left, cd or 0
        end
    end
    local windowStart = digData.WindowStart or 0
    local completed = digData.Completed or 0
    local now = os.time()
    if windowStart == 0 or now - windowStart >= 3600 then
        return 10, 0
    end
    local left = math.max(0, 10 - completed)
    local cd = math.max(0, 3600 - (now - windowStart))
    return left, cd
end

local function digCursor(round, t)
    local v8 = (math.max(0, t - round.Epoch) * 0.6 * round.Speed + round.Phase) % 2
    if v8 > 1 then v8 = 2 - v8 end
    local v9
    if v8 < 0.5 then
        v9 = 2 * v8 * v8
    else
        v9 = 1 - (-2 * v8 + 2) ^ 2 / 2
    end
    return (v8 + v9) / 2
end

local function solveDigHitTime(round)
    local now = Workspace:GetServerTimeNow()
    local start = math.max(now, round.Epoch)
    local speed = round.Speed or 1.2
    local period = 2.0 / (0.6 * speed)
    local steps = math.floor(period / 0.005) + 10
    local bestT = start
    local bestDiff = math.huge
    local critMargin = (round.Width or 0.3) * 0.4 / 2

    for i = 0, steps do
        local testT = start + i * 0.005
        local c = digCursor(round, testT)
        local diff = math.abs(c - round.Center)
        if diff < bestDiff then
            bestDiff = diff
            bestT = testT
            if diff <= critMargin * 0.5 then
                break
            end
        end
    end
    return bestT
end

task.spawn(function()
    while scriptRunning do
        if Dig.Enabled and World.Blocked("Main") then task.wait(1) elseif Dig.Enabled and Dig.BeginRemote and Dig.HitRemote and not Travel.Busy and not Defense.Active then
            local left, cooldown = Dig.GetAllowance()
            if left <= 0 then
                Dig.Status = string.format("Cooldown (%02d:%02d)", math.floor(cooldown / 60), cooldown % 60)
                if Dig.SavedCFrame and Dig.AutoReturn then
                    local hrp = getHRP()
                    if hrp then
                        hrp.CFrame = Dig.SavedCFrame
                        task.wait(0.2)
                        restoreCharacterCollisions()
                    end
                    Dig.SavedCFrame = nil
                end
                task.wait(math.clamp(cooldown, 2, 10))
            else
                if not Dig.IsAtSite() then
                    if Dig.AutoTeleport then
                        Dig.Status = "Teleporting to Digsite..."
                        local hrp = getHRP()
                        if hrp and not Dig.SavedCFrame then
                            Dig.SavedCFrame = hrp.CFrame
                        end
                        Dig.Teleport()
                        task.wait(0.5)
                    else
                        Dig.Status = "Waiting: Not at Digsite"
                        task.wait(1)
                    end
                end

                if Dig.IsAtSite() then
                    Dig.Status = "Starting Dig..."
                    Dig.Active = true

                    local beginResult = isolated(Dig.BeginRemote.InvokeServer, Dig.BeginRemote)

                    if type(beginResult) == "table" then
                        if beginResult.Error then
                            if beginResult.Error == "Cooldown" then
                                -- Handled
                            elseif beginResult.Error == "Busy" then
                                if Dig.CancelRemote and beginResult.Id then
                                    isolated(Dig.CancelRemote.InvokeServer, Dig.CancelRemote, beginResult.Id)
                                end
                                task.wait(0.5)
                            else
                                task.wait(0.5)
                            end
                        elseif beginResult.Id and beginResult.Round then
                            local session = beginResult
                            local roundCount = 0

                            while scriptRunning and Dig.Enabled and session and not session.Complete do
                                roundCount = roundCount + 1
                                Dig.Status = string.format("Digging (Round %d, Lives: %s)", roundCount, tostring(session.Remaining or "?"))

                                local rnd = session.Round
                                local now = Workspace:GetServerTimeNow()

                                if now < rnd.Epoch then
                                    task.wait(rnd.Epoch - now)
                                end

                                local bestT = Workspace:GetServerTimeNow()
                                if Dig.PerfectHits then
                                    bestT = solveDigHitTime(rnd)
                                    local waitSec = bestT - Workspace:GetServerTimeNow()
                                    if waitSec > 0 then
                                        task.wait(waitSec)
                                    end
                                end

                                local hitTimestamp = Workspace:GetServerTimeNow()
                                local hitRes = isolated(Dig.HitRemote.InvokeServer, Dig.HitRemote, session.Id, rnd.Sequence, hitTimestamp)

                                if type(hitRes) == "table" then
                                    if hitRes.Complete then
                                        Dig.TotalWon = Dig.TotalWon + 1
                                        local rewardName = hitRes.Reward or session.Reward or "Treasure"
                                        local amount = hitRes.Amount or 1
                                        Dig.Items[rewardName] = (Dig.Items[rewardName] or 0) + amount
                                        Dig.Status = string.format("Dug %s x%s!", rewardName, tostring(amount))

                                        notify({
                                            Title = "Dig Complete",
                                            Content = string.format("Found %s x%s! (%d digs remaining)", rewardName, tostring(amount), math.max(0, left - 1)),
                                            Type = "Success",
                                            Duration = 3,
                                        })

                                        if Dig.AutoClosePopup then
                                            task.delay(0.2, function()
                                                if Dig.RewardPopup and Dig.RewardPopup.Close then
                                                    isolated(Dig.RewardPopup.Close, Dig.RewardPopup)
                                                end
                                            end)
                                        end

                                        task.wait(1.0)
                                        break
                                    elseif hitRes.Round then
                                        session = hitRes
                                        task.wait(Dig.Delay)
                                    elseif hitRes.Error then
                                        task.wait(0.5)
                                        break
                                    else
                                        break
                                    end
                                else
                                    task.wait(0.5)
                                    break
                                end
                            end
                        end
                    else
                        task.wait(1)
                    end

                    Dig.Active = false
                    task.wait(0.5)
                end
            end
        else
            Dig.Status = "Idle"
            task.wait(0.5)
        end
    end
end)
end)

-- ------------------------------------------------------------------------
-- Background Anti-AFK
-- ------------------------------------------------------------------------
track(LocalPlayer.Idled:Connect(function()
    if Travel.AntiAfk == false then return end
    VirtualUser:CaptureController()
    VirtualUser:ClickButton2(Vector2.new())
end))

-- ------------------------------------------------------------------------
-- Cleanup Hook
-- ------------------------------------------------------------------------
if getgenv then
    getgenv().LarphubCleanup = function()
        scriptRunning = false
        Farm.TapEnabled = false
        Farm.RebirthEnabled = false
        Hatch.Enabled = false
        Golden.Enabled = false
        Farm.IndexEnabled = false
        Farm.QuestsEnabled = false
        Chest.BreakEnabled = false
        Dig.Enabled = false
        PetEquip.Enabled = false
        blacklistedTargets = {}
        if currentTween then
            pcall(function() currentTween:Cancel() end)
            currentTween = nil
        end
        restoreCharacterCollisions()
        if origHatchPlay and Mod.HatchRenderer then
            Mod.HatchRenderer.Play = origHatchPlay
        end
        if origSecretPlay and Mod.SecretHatchRenderer then
            Mod.SecretHatchRenderer.Play = origSecretPlay
        end
        -- イベント接続 (ハッチ結果・Anti-AFK・チェスト監視など) を全部切る
        for _, c in ipairs(connections) do
            pcall(function() c:Disconnect() end)
        end
        table.clear(connections)
        -- トラッカーとウィンドウも消す (再実行で UI が二重にならないように)
        if HatchHUD then
            pcall(function() HatchHUD:Destroy() end)
            HatchHUD = nil
        end
        if Window and Window.Destroy then
            pcall(function() Window:Destroy() end)
        end
    end
end

-- ------------------------------------------------------------------------
-- Discord Webhook
--   名前は "Larphub" 固定、アイコンは Larphub のロゴ
--   レアハッチ / シークレット (メンション付き) / 定期サマリー / Auto Golden 完了 を送る
--   短い間に出たものは 1 つのメッセージにまとめ (最大 10 件)、Discord の送信制限 (429) も待って送り直す
-- ------------------------------------------------------------------------
run(function()
    local LOGO_ASSET_ID = "113611982917241" -- Aozora / Larphub のロゴ
    local WEBHOOK_NAME = "Larphub"
    local ACCENT = 0x0A84FF

    local S = {
        Enabled = false,
        Url = "",
        MinRarity = "Mythical",
        TierAlerts = false,     -- Golden / Shiny などはレア度に関係なく送る
        Ping = true,            -- シークレットでメンション
        PingUserId = "",        -- 空なら @everyone
        Summary = false,
        SummaryMinutes = 30,
        GoldenDone = true,
        ShowUsername = false,
        -- 機能ごとの通知 (false で送らない)
        Events = { Diamond = false, Rainbow = true, Enchant = true, Honey = false, Defense = true, Fishing = true, Fusion = true, Expedition = false, Island = true },
        PingRareEvents = true,   -- Rainbow / シークレットのエンチャント / 釣れたペットでメンション
        FeatureStats = true,     -- サマリーに各機能の成績を入れる
        Currencies = true,       -- サマリーに所持金を入れる
        SummaryAlways = false,   -- ハッチしていなくてもサマリーを送る
    }

    local hook = { Settings = S, LastStatus = "not sent yet", LastSentAt = nil }
    local queue = {}
    local pingNext = false
    local dropped = 0
    local thumbCache = {}
    local logoUrl = nil
    local lastSummaryAt = os.clock()
    local lastSummaryTotal = 0

    -- エクスプロイトごとに名前が違う HTTP 関数
    local httpRequest = request or http_request or (syn and syn.request) or (http and http.request) or (fluxus and fluxus.request)

    local function trim(s)
        return (string.gsub(tostring(s or ""), "^%s+", ""):gsub("%s+$", ""))
    end

    function hook:IsValidUrl(url)
        url = url or S.Url
        return type(url) == "string"
            and (string.match(url, "^https://discord%.com/api/webhooks/%d+/[%w%-_]+$") ~= nil
            or string.match(url, "^https://discordapp%.com/api/webhooks/%d+/[%w%-_]+$") ~= nil
            or string.match(url, "^https://canary%.discord%.com/api/webhooks/%d+/[%w%-_]+$") ~= nil
            or string.match(url, "^https://ptb%.discord%.com/api/webhooks/%d+/[%w%-_]+$") ~= nil)
    end

    local function colorInt(c)
        return math.floor(c.R * 255 + 0.5) * 65536 + math.floor(c.G * 255 + 0.5) * 256 + math.floor(c.B * 255 + 0.5)
    end

    local function commas(n)
        n = tonumber(n) or 0
        if n >= 1e12 then return formatNumber(n) end
        local s = tostring(math.floor(n))
        local out = string.reverse((string.gsub(string.reverse(s), "(%d%d%d)", "%1,")))
        return (string.gsub(out, "^,", ""))
    end

    local function clock(sec)
        sec = math.max(0, math.floor(sec or 0))
        local h, m, s = math.floor(sec / 3600), math.floor(sec % 3600 / 60), sec % 60
        if h > 0 then return string.format("%dh %02dm", h, m) end
        return string.format("%dm %02ds", m, s)
    end

    -- Roblox のアセット ID → Discord で表示できる画像の URL (rbxcdn)。結果は覚えておく
    local function assetThumb(id)
        id = tostring(id or "")
        if id == "" then return nil end
        if thumbCache[id] ~= nil then return thumbCache[id] or nil end
        local url, pending = nil, false
        -- 画像がまだ作られていない (Pending) 時は少し待ってもう一度だけ聞く
        for attempt = 1, 2 do
            pending = false
            pcall(function()
                local body = game:HttpGet("https://thumbnails.roblox.com/v1/assets?assetIds=" .. id
                    .. "&returnPolicy=PlaceHolder&size=420x420&format=Png&isCircular=false")
                local data = HttpService:JSONDecode(body)
                local entry = data and data.data and data.data[1]
                if entry and entry.state == "Completed" and type(entry.imageUrl) == "string" then
                    url = entry.imageUrl
                elseif entry and entry.state == "Pending" then
                    pending = true
                end
            end)
            if url or not pending then break end
            if attempt == 1 then task.wait(1.5) end
        end
        if url or not pending then
            thumbCache[id] = url or false -- まだ作成中なら覚えずに、次の時にまた聞く
        end
        return url
    end

    -- ペットの写真に使える画像のアセット ID を、良い順に並べる
    --   Golden / Diamond の専用画像 → Portrait (肖像) → Image → イベントペットのカタログ
    --   (3D モデルのペットでも、PetVisualConfig に 3D 化される前の画像や肖像が残っていることが多い)
    local function petImageIds(petName, tier)
        local ids, seen = {}, {}
        local function add(s)
            if type(s) ~= "string" or s == "" then return end
            local id = string.match(s, "id=(%d+)") or string.match(s, "(%d+)$")
            if id and not seen[id] then
                seen[id] = true
                table.insert(ids, id)
            end
        end
        local v = Mod.PetVisualConfig and Mod.PetVisualConfig[petName]
        if type(v) == "table" then
            if tier == "Golden" then add(v.ImageGolden) elseif tier == "Diamond" then add(v.ImageDiamond) end
            add(v.Portrait)
            if v.RectOffset == nil then add(v.Image) end -- スプライトシートは丸ごと出てしまうので使わない
            if v.RectOffset == nil then add(v.ImageGolden) end
        end
        local c = Mod.OriginalPetCatalog and Mod.OriginalPetCatalog[petName]
        if type(c) == "table" then add(c.Image) end
        return ids
    end

    local function petThumb(petName, tier)
        for _, id in ipairs(petImageIds(petName, tier)) do
            local url = assetThumb(id)
            if url then return url end
        end
        return nil
    end

    -- その卵でそのペットが出る確率 → "1 in 1,000"
    local function petOdds(eggName, petName)
        local cfg = Mod.LaunchEggConfig and Mod.LaunchEggConfig[eggName]
        if type(cfg) ~= "table" then return nil end
        if type(cfg.Pets) == "table" and type(cfg.Pets[petName]) == "number" and cfg.Pets[petName] > 0 then
            local pct = cfg.Pets[petName]
            if pct >= 1 then return string.format("%g%%", pct) end
            return "1 in " .. commas(math.floor(100 / pct + 0.5))
        end
        if type(cfg.Secrets) == "table" and type(cfg.Secrets[petName]) == "number" then
            return "1 in " .. commas(cfg.Secrets[petName])
        end
        return nil
    end

    local function footer()
        local text = "Larphub · Tapping Simulator"
        if S.ShowUsername and LocalPlayer then
            text = text .. " · " .. LocalPlayer.Name
        end
        return { text = text, icon_url = logoUrl }
    end

    local function timestamp()
        local ok, iso = pcall(function() return DateTime.now():ToIsoDate() end)
        return ok and iso or nil
    end

    local function sessionFields()
        local _, epm = getHatchSpeed()
        local elapsed = hatchTracker.sessionStartTime and (os.clock() - hatchTracker.sessionStartTime) or 0
        return {
            { name = "Hatched", value = commas(hatchTracker.totalHatched), inline = true },
            { name = "Speed", value = string.format("%s / min", commas(epm)), inline = true },
            { name = "Session", value = clock(elapsed), inline = true },
        }
    end

    -- ---- 送信 ----------------------------------------------------------------
    local function post(payload)
        if not httpRequest then
            return false, L("このエクスプロイトは HTTP リクエスト (request) に対応していません")
        end
        if not hook:IsValidUrl() then
            return false, L("Webhook URL が正しくありません")
        end
        payload.username = WEBHOOK_NAME
        payload.avatar_url = logoUrl
        local body = HttpService:JSONEncode(payload)
        for _ = 1, 3 do
            local ok, res = pcall(httpRequest, {
                Url = S.Url, Method = "POST", Body = body,
                Headers = { ["Content-Type"] = "application/json" },
            })
            if not ok then
                return false, tostring(res)
            end
            local code = tonumber(res and (res.StatusCode or res.Status)) or 0
            if code >= 200 and code < 300 then
                return true, code
            end
            if code == 429 then
                -- 送りすぎ: Discord が言う秒数だけ待ってから送り直す
                local wait = 2
                pcall(function()
                    local d = HttpService:JSONDecode(res.Body)
                    wait = math.clamp(tonumber(d.retry_after) or 2, 0.5, 30)
                end)
                task.wait(wait)
            else
                return false, "HTTP " .. tostring(code)
            end
        end
        return false, "rate limited"
    end

    local function mention()
        local id = trim(S.PingUserId)
        if id ~= "" and string.match(id, "^%d+$") then
            return "<@" .. id .. ">", { users = { id } }
        end
        return "@everyone", { parse = { "everyone" } }
    end

    local function enqueue(embed, ping)
        table.insert(queue, embed)
        if ping then pingNext = true end
        -- 溜まりすぎたら古いものから捨てて、最後に「ほか N 件」と書く
        while #queue > 30 do
            table.remove(queue, 1)
            dropped = dropped + 1
        end
    end

    local function flush()
        if #queue == 0 then return end
        local embeds = {}
        for _ = 1, math.min(10, #queue) do
            local e = table.remove(queue, 1)
            if e._thumbPet then
                local url = petThumb(e._thumbPet, e._thumbTier)
                -- URL が無い時は画像ごと付けない (空だと Discord が拒否する)
                -- シークレットは大きな画像、それ以外は右上の小さな画像
                if url then
                    if e._bigImage then e.image = { url = url } else e.thumbnail = { url = url } end
                end
            end
            e._thumbPet, e._thumbTier, e._bigImage = nil, nil, nil
            table.insert(embeds, e)
        end
        if dropped > 0 and #embeds > 0 then
            local last = embeds[#embeds]
            last.description = (last.description or "") .. string.format("\n*+%d more not shown*", dropped)
            dropped = 0
        end
        local payload = { embeds = embeds }
        if pingNext then
            pingNext = false
            local content, allowed = mention()
            payload.content = content
            payload.allowed_mentions = allowed
        else
            payload.allowed_mentions = { parse = {} }
        end
        local ok, info = post(payload)
        hook.LastStatus = ok and "sent" or ("failed: " .. tostring(info))
        if ok then hook.LastSentAt = os.clock() end
        if not ok then warn("[Larphub] webhook: " .. tostring(info)) end
    end

    -- ---- イベント ------------------------------------------------------------
    local function wantsPet(p)
        if getRarityBucket(p.Rarity) == "Secret" then return true end
        if (p.Rank or 0) >= (rarityRank[S.MinRarity] or rarityRank.Mythical) then return true end
        if S.TierAlerts and ((p.Tier and p.Tier ~= "Normal") or p.Mutation == "Shiny") then return true end
        return false
    end

    function hook:OnHatch(eggName, batch, autoStopped)
        if not S.Enabled or type(batch) ~= "table" then return end
        for _, p in ipairs(batch) do
            if wantsPet(p) then
                local isSecret = getRarityBucket(p.Rarity) == "Secret"
                local tags = {}
                if p.Tier and p.Tier ~= "Normal" then table.insert(tags, tostring(p.Tier)) end
                if p.Mutation and p.Mutation ~= "Normal" and p.Mutation ~= "" then table.insert(tags, tostring(p.Mutation)) end
                local fields = {
                    { name = "Egg", value = tostring(eggName or "?"), inline = true },
                    { name = "Odds", value = petOdds(eggName, p.Name) or "?", inline = true },
                    { name = "Rarity", value = tostring(p.Rarity), inline = true },
                }
                for _, f in ipairs(sessionFields()) do table.insert(fields, f) end
                if isSecret and autoStopped then
                    table.insert(fields, { name = "Auto Hatch", value = "stopped (Auto Stop on Secret)", inline = false })
                end
                enqueue({
                    title = isSecret and ("🚨 SECRET HATCHED · " .. p.Name) or ("✨ " .. p.Name),
                    description = string.format("**%s**%s", tostring(p.Rarity), #tags > 0 and ("  ·  " .. table.concat(tags, " · ")) or ""),
                    color = colorInt(RARITY_COLORS[getRarityBucket(p.Rarity)] or Color3.fromRGB(10, 132, 255)),
                    fields = fields,
                    _thumbPet = p.Name, -- 画像の URL は送る直前に取る (ここで通信を待たない)
                    _thumbTier = p.Tier,
                    _bigImage = isSecret,
                    footer = footer(),
                    timestamp = timestamp(),
                }, isSecret and S.Ping)
            end
        end
    end

    function hook:SendSummary()
        local counts = hatchTracker.rarityCounts
        local lines = {}
        for i = #RARITY_ORDER, 1, -1 do
            local k = RARITY_ORDER[i]
            if (counts[k] or 0) > 0 then
                table.insert(lines, string.format("%s **%s**", k, commas(counts[k])))
            end
        end
        local species = {}
        for _, sp in pairs(hatchTracker.species) do table.insert(species, sp) end
        table.sort(species, function(a, b)
            if a.Rank ~= b.Rank then return a.Rank > b.Rank end
            return a.Count > b.Count
        end)
        local top = {}
        for i = 1, math.min(5, #species) do
            table.insert(top, string.format("%s ×%s", species[i].Name, commas(species[i].Count)))
        end
        local fields = sessionFields()
        table.insert(fields, { name = "Coins Spent", value = formatNumber(hatchTracker.totalCoinsSpent), inline = true })
        table.insert(fields, { name = "Egg", value = tostring(hatchTracker.lastEggName), inline = true })
        local best = hatchTracker.bestPet
        table.insert(fields, { name = "Best Pull", value = best and string.format("%s (%s)", best.Name, best.Rarity) or "-", inline = true })
        table.insert(fields, { name = "Rarity", value = #lines > 0 and table.concat(lines, "\n") or "-", inline = true })
        table.insert(fields, { name = "Top Drops", value = #top > 0 and table.concat(top, "\n") or "-", inline = true })
        if S.FeatureStats then
            local stats = {}
            local function add(label, n, extra)
                if (tonumber(n) or 0) > 0 then table.insert(stats, string.format("%s **%s**%s", label, commas(n), extra or "")) end
            end
            local kinds = {}
            for k, n in pairs(Chest.KindCounts) do table.insert(kinds, string.format("%s %s", k, commas(n))) end
            table.sort(kinds)
            add("Broken", Chest.BrokenCount, #kinds > 0 and (" (" .. table.concat(kinds, ", ") .. ")") or "")
            add("Golden", Golden.Crafted)
            add("Diamond", Machines.DiamondMade)
            add("Rainbow", Machines.RainbowMade)
            add("Enchanted", Enchant.Matched, string.format(" (%s rolls)", commas(Enchant.Rolls)))
            add("Honey Pot", Honey.Claimed)
            add("Defense Runs", Defense.Runs, string.format(" (best wave %d)", Defense.BestThisSession))
            add("Fish Reeled", Fishing.Reeled, string.format(" · bowl %s", commas(Fishing.Collected)))
            add("Expeditions", Extra.Expedition.Collected)
            add("Fusions", Extra.Fusion.Claimed)
            add("Shiny Stars", Extra.Stars.Collected)
            add("Lucky Duckies", Extra.Ducky.Claimed)
            table.insert(fields, { name = "Features", value = #stats > 0 and table.concat(stats, "\n") or "-", inline = false })
        end
        if S.Currencies then
            local data = getPlayerData()
            local money = {}
            for key, n in pairs(data and type(data.Currencies) == "table" and data.Currencies or {}) do
                if type(n) == "number" and n > 0 then table.insert(money, { key, n }) end
            end
            table.sort(money, function(a, b) return a[1] < b[1] end)
            local lines = {}
            for i = 1, math.min(8, #money) do table.insert(lines, string.format("%s **%s**", money[i][1], formatNumber(money[i][2]))) end
            if #lines > 0 then table.insert(fields, { name = "Currencies", value = table.concat(lines, "\n"), inline = false }) end
        end
        enqueue({
            title = "📊 Session Summary",
            color = ACCENT,
            fields = fields,
            _thumbPet = best and best.Name or nil,
            footer = footer(),
            timestamp = timestamp(),
        }, false)
        lastSummaryAt = os.clock()
        lastSummaryTotal = hatchTracker.totalHatched
    end

    function hook:OnGoldenDone(count, reachedTarget)
        if not S.Enabled or not S.GoldenDone then return end
        enqueue({
            title = "👑 Auto Golden finished",
            description = reachedTarget and string.format("Reached the target: **%d** Golden pets", count)
                or string.format("Crafted **%d** Golden pets (no more eligible pets)", count),
            color = 0xFFD60A,
            footer = footer(),
            timestamp = timestamp(),
        }, false)
    end

    -- テスト送信: 結果を (成功 / 失敗の理由) で返す
    function hook:Test()
        if not self:IsValidUrl() then
            return false, L("Webhook URL が正しくありません (https://discord.com/api/webhooks/... の形)")
        end
        local ok, info = post({
            embeds = { {
                title = "✅ Webhook connected",
                description = L("Larphub からの通知がこのチャンネルに届きます"),
                color = ACCENT,
                fields = {
                    { name = "Min Rarity", value = S.MinRarity, inline = true },
                    { name = "Secret Ping", value = S.Ping and (trim(S.PingUserId) ~= "" and "user" or "@everyone") or "off", inline = true },
                    { name = "Summary", value = S.Summary and string.format("every %d min", S.SummaryMinutes) or "off", inline = true },
                },
                footer = footer(),
                timestamp = timestamp(),
            } },
            allowed_mentions = { parse = {} },
        })
        hook.LastStatus = ok and "test sent" or ("failed: " .. tostring(info))
        if ok then hook.LastSentAt = os.clock() end
        return ok, info
    end

    -- URL はトークン入りなので、普通の設定ファイルではなく専用のファイルに保存する
    local URL_FILE = "Larphub/webhook.json"

    function hook:SetUrl(url, persist)
        S.Url = trim(url)
        if persist and type(writefile) == "function" then
            pcall(function()
                if type(isfolder) == "function" and type(makefolder) == "function" and not isfolder("Larphub") then
                    makefolder("Larphub")
                end
                writefile(URL_FILE, HttpService:JSONEncode({ url = S.Url }))
            end)
        end
    end

    -- 画面に出す用の短い形 (例: webhook …6868)
    function hook:ShortUrl()
        local id = string.match(S.Url, "/webhooks/(%d+)/")
        return id and ("webhook …" .. string.sub(id, -4)) or "webhook"
    end

    pcall(function()
        if type(isfile) == "function" and type(readfile) == "function" and isfile(URL_FILE) then
            local d = HttpService:JSONDecode(readfile(URL_FILE))
            if type(d) == "table" and type(d.url) == "string" then
                S.Url = trim(d.url)
            end
        end
    end)

    -- ロゴの URL を先に取っておく
    task.spawn(function()
        logoUrl = assetThumb(LOGO_ASSET_ID)
    end)

    -- 送信ループ: 1.5 秒ごとにまとめて送る + 定期サマリー
    task.spawn(function()
        while scriptRunning do
            task.wait(1.5)
            if S.Enabled and hook:IsValidUrl() then
                if S.Summary and os.clock() - lastSummaryAt >= S.SummaryMinutes * 60
                    and (S.SummaryAlways or hatchTracker.totalHatched > lastSummaryTotal) then
                    pcall(function() hook:SendSummary() end)
                end
                local ok, err = pcall(flush)
                if not ok then warn("[Larphub] webhook: " .. tostring(err)) end
            elseif not S.Enabled then
                table.clear(queue)
                pingNext = false
            end
        end
    end)

    -- 機能ごとの通知: spec = { title, description, color, fields, pet, tier, rare }
    function hook:Feature(kind, spec)
        if not S.Enabled or type(spec) ~= "table" or S.Events[kind] == false then return end
        local fields = {}
        for _, f in ipairs(type(spec.fields) == "table" and spec.fields or {}) do table.insert(fields, f) end
        enqueue({
            title = tostring(spec.title or kind),
            description = spec.description,
            color = spec.color or ACCENT,
            fields = #fields > 0 and fields or nil,
            _thumbPet = spec.pet,
            _thumbTier = spec.tier,
            footer = footer(),
            timestamp = timestamp(),
        }, spec.rare == true and S.PingRareEvents)
    end

    Webhook = hook
end)

-- ------------------------------------------------------------------------
-- Hatch Tracker HUD (別ファイル hatch_tracker.lua を loadstring で読み込む)
--   1. Larphub/hatch_tracker.lua が手元にあればそれを使う (テスト用)
--   2. 無ければ TRACKER_URL からダウンロード
-- ------------------------------------------------------------------------
local TRACKER_URL = "https://larphub.ryotogucci.workers.dev/hatchtracker?k=ILOVELARPSSSSSS"

local function createHatchHUD()
    local src = nil
    pcall(function()
        if type(isfile) == "function" and type(readfile) == "function" and isfile("Larphub/hatch_tracker.lua") then
            src = readfile("Larphub/hatch_tracker.lua")
        end
    end)
    if not src then
        local ok, body = pcall(function() return game:HttpGet(TRACKER_URL) end)
        if ok and type(body) == "string" and body ~= "" then src = body end
    end
    if not src then
        error(L("hatch_tracker.lua を読み込めませんでした (") .. TRACKER_URL .. ")", 0)
    end
    local chunk, compileErr = loadstring(src)
    if not chunk then
        error(L("hatch_tracker.lua の読み込みに失敗: ") .. tostring(compileErr), 0)
    end
    local factory = chunk()
    if type(factory) ~= "function" then
        error(L("hatch_tracker.lua が関数を返しませんでした (URL の中身を確認してください)"), 0)
    end
    return factory({
        Aozora = Aozora, Acon = Acon, Window = Window, tracker = hatchTracker,
        RARITY_ORDER = RARITY_ORDER, RARITY_COLORS = RARITY_COLORS, rarityRank = rarityRank,
        getRarityBucket = getRarityBucket, getHatchSpeed = getHatchSpeed,
        getEggForecast = getEggForecast, getSecretPity = getSecretPity,
        getBestAffordableEgg = getBestAffordableEgg, formatNumber = formatNumber,
        setPetIcon = setPetIcon, clearPetIcon = clearPetIcon, petIconReady = petIconReady,
        resetHatchTracker = resetHatchTracker, notify = notify,
        Lang = Lang.Code, -- 表示の言語 ("ja" / "en")
        isHatching = function() return Hatch.Enabled end,
        hatchMode = function() return Hatch.Mode end,
        selectedEgg = function() return Hatch.SelectedEgg end,
        hatchCount = function() return Hatch.Count end,
    })
end

-- ------------------------------------------------------------------------
-- Aozora UI Setup
-- ------------------------------------------------------------------------
-- (Acon / Aozora / Window は先頭で宣言済み。ここで代入する)
Acon = loadstring(game:HttpGet("https://larphub.ryotogucci.workers.dev/acon?k=ILOVELARPSSSSSS"))()
Aozora = loadstring(game:HttpGet("https://larphub.ryotogucci.workers.dev/aozora?k=ILOVELARPSSSSSS"))()

-- UI の操作を順に実行するループ (このスレッドは権限が下がらない)
track(RunService.Heartbeat:Connect(function()
    if #uiJobs == 0 then return end
    local jobs = uiJobs
    uiJobs = {}
    for _, job in ipairs(jobs) do
        local ok, err = pcall(job)
        if not ok then warn("[Larphub] ui: " .. tostring(err)) end
    end
end))

Window = Aozora:CreateWindow({
    Name = "Larphub",
    Subtitle = "Tap Simulator",
    Theme = "iOS",
    Loading = {
        Title = "Larphub",
        Duration = 0.8,
        Steps = { "initializing", "ready" },
        Ready = "ready",
    },
    ToggleUIKeybind = "RightShift",
    Size = UDim2.fromOffset(700, 520),
    KeybindList = { Title = "keybinds", Side = "Right", HideWhenEmpty = true }, -- キーが 1 つも無い時は隠す
    CommandPalette = true,               -- Ctrl + K で全部の項目を検索して飛べる
    Home = { Name = "Home", Desc = "overview", Welcome = "hello, " }, -- あいさつと fps / ping のカード (下に状態とスイッチを足す)
    OpenButton = true,
    ConfigurationSaving = { Enabled = true, FolderName = "Larphub", FileName = "tapsim_config" },
    Discord = {
        Enabled = true,
        AutoJoin = false,        -- 勝手に開かず、参加するか聞く
        RememberJoins = true,    -- 参加した人には次から出さない
        RememberDecline = false, -- 断った人には次に開いた時にまた出す
        Title = L("Discord に参加しよう"),
        Text = L("アップデートやお知らせはここで出します"),
        JoinText = L("参加する"),
        LaterText = L("あとで"),
    },
    KeySystem = false,
})

-- タブの要素は do ... end の中で作る (トップレベルの local が Luau の上限 200 を超えないように)
-- 後のループから参照するものだけ外で宣言しておく
local RebirthSlotDropdown, EggDropdown, Watermark

Watermark = Window:CreateWatermark({
    Text = "Larphub",
    Stats = { "fps", "ping", "time" },
})

-- 見出しの「Tap Simulator」の所に画像 (72858262610964) を出す。読み込めなければ文字のまま
run(function()
    local sub = Window._subtitle
    if not (sub and sub.Parent) then return end
    local img = Instance.new("ImageLabel")
    img.Name = "SubtitleImage"
    img.BackgroundTransparency = 1
    img.Position = UDim2.new(sub.Position.X.Scale, sub.Position.X.Offset, sub.Position.Y.Scale, sub.Position.Y.Offset - 3)
    img.Size = UDim2.fromOffset(130, 20)
    img.ScaleType = Enum.ScaleType.Fit
    img.ImageTransparency = 1
    img.ZIndex = sub.ZIndex
    img.Image = "rbxassetid://72858262610964"
    img.Parent = sub.Parent
    task.spawn(function()
        -- 画像の ID でも decal の ID でも出るように、だめならサムネイルで読み直す
        local deadline = os.clock() + 3
        repeat task.wait(0.1) until img.IsLoaded or os.clock() > deadline
        if not img.IsLoaded then
            img.Image = "rbxthumb://type=Asset&id=72858262610964&w=420&h=420"
            deadline = os.clock() + 4
            repeat task.wait(0.1) until img.IsLoaded or os.clock() > deadline
        end
        if img.IsLoaded then
            img.ImageTransparency = 0
            sub.TextTransparency = 1
        else
            img:Destroy()
        end
    end)
end)

-- 画面に常駐するハッチトラッカー (失敗しても他の機能は動くように pcall)
run(function()
    local ok, result = pcall(createHatchHUD)
    if ok then
        HatchHUD = result
    else
        warn("[Larphub] hatch tracker could not be created: " .. tostring(result))
    end
end)

-- ========================================================================
-- UI のきまり
--   ・どのタブも全幅のカードを上から並べる (2 列の狭い枠は使わない)
--   ・一番上に「今の状態」、次に「メインのスイッチ」、細かい調整は折りたたみの中
--   ・「その設定の時だけ必要な項目」は DependsOn で出し入れする
--   ・状態の表示は live() で更新する (値は裏のスレッドで計算し、UI への反映は UI のループで行う)
-- ========================================================================
local function live(seconds, compute)
    task.spawn(function()
        while scriptRunning do
            local ok, apply = pcall(compute)
            if ok and type(apply) == "function" then
                onUi(apply)
            end
            task.wait(seconds)
        end
    end)
end

-- ========================================================================
-- Farm: タップ / リバース / 報酬
-- ========================================================================
run(function()
local FarmTab = Window:CreateTab({ Name = "Farm", Desc = "tap · rebirth · rewards", Icon = "zap" })

FarmTab:CreateLabel({
    Text = "...",
    Update = function()
        local data = getPlayerData()
        local coins = data and World.Coins(data) or 0
        local gems = data and World.Gems(data) or 0
        return string.format("%s  ·  tap %s  ·  rebirth %s  ·  skills %s  ·  coins %s  ·  gems %s",
            World.Name(World.Key(data)), Farm.TapEnabled and "●" or "○", Farm.RebirthEnabled and "●" or "○", Skill.Enabled and "●" or "○",
            formatNumber(coins), formatNumber(gems))
    end,
    UpdateRate = 0.5,
})

-- ---- Tap ---------------------------------------------------------------
FarmTab:CreateSection({ Name = "Tap", Icon = "zap" })

FarmTab:CreateToggle({
    Name = "Auto Tap",
    Icon = "zap",
    IconColor = Aozora.Colors.green,
    Desc = L("ずっとタップし続ける"),
    CurrentValue = false,
    Flag = "AutoTapEnabled",
    Callback = function(v)
        Farm.TapEnabled = v
    end,
})

FarmTab:CreateSlider({
    Name = "Tap Delay",
    Icon = "timer",
    IconColor = Aozora.Colors.orange,
    Desc = L("小さいほど速い"),
    Range = { 0.005, 0.1 },
    Increment = 0.005,
    Suffix = "s",
    CurrentValue = 0.01,
    Flag = "TapDelay",
    Callback = function(v)
        Farm.TapDelay = v
    end,
})

-- ---- Rebirth -----------------------------------------------------------
FarmTab:CreateSection({ Name = "Rebirth", Icon = "rotate-cw" })

FarmTab:CreateToggle({
    Name = "Auto Rebirth",
    Icon = "rotate-cw",
    IconColor = Aozora.Colors.green,
    CurrentValue = false,
    Flag = "AutoRebirthEnabled",
    Callback = function(v)
        Farm.RebirthEnabled = v
    end,
})

FarmTab:CreateSegment({
    Name = "Slot",
    Icon = "sliders-horizontal",
    IconColor = Aozora.Colors.blue,
    Desc = L("Auto Max: 買える一番上"),
    Options = { "Auto Max", "Selected Slot" },
    CurrentOption = "Auto Max",
    Flag = "RebirthMode",
    Callback = function(v)
        Farm.RebirthMode = v
    end,
})

-- 解放スロット一覧の生成
local initialUnlocked = getUnlockedSlotCount()
Farm.LastSlotCount = initialUnlocked
local slotOptionList = {}
for i = 1, math.max(initialUnlocked, 1) do
    local amt = getRebirthSlotInfo(i)
    table.insert(slotOptionList, string.format("Slot %d (+%s)", i, formatNumber(amt)))
end

-- Selected Slot の時だけ出る
RebirthSlotDropdown = FarmTab:CreateDropdown({
    Name = "Target Slot",
    Icon = "list-ordered",
    IconColor = Aozora.Colors.purple,
    Desc = L("解放済みのスロット"),
    Options = slotOptionList,
    CurrentOption = slotOptionList[1],
    Flag = "TargetRebirthSlot",
    DependsOn = { Flag = "RebirthMode", Value = "Selected Slot" },
    Callback = function(opt)
        if type(opt) == "string" then
            local num = opt:match("Slot (%d+)")
            if num then
                Farm.RebirthSlot = tonumber(num) or 1
            end
        end
    end,
})

FarmTab:CreateLabel({
    Text = "...",
    Update = function()
        local bestSlot = getBestAffordableSlot()
        if bestSlot then
            local amt = getRebirthSlotInfo(bestSlot)
            return string.format(L("今リバースできる一番上: slot %d (+%s)"), bestSlot, formatNumber(amt))
        end
        local _, price = getRebirthSlotInfo(1)
        return string.format(L("次のリバースまで: %s coins"), formatNumber(price))
    end,
    UpdateRate = 0.5,
})

-- ---- Rewards -----------------------------------------------------------
FarmTab:CreateSection({ Name = "Rewards", Icon = "gift" })

FarmTab:CreateToggle({
    Name = "Index Rewards",
    Icon = "book-open",
    IconColor = Aozora.Colors.teal,
    Desc = L("図鑑の報酬を自動で受け取る"),
    CurrentValue = false,
    Flag = "AutoClaimIndexRewards",
    Callback = function(v)
        Farm.IndexEnabled = v
        if v then
            task.spawn(claimAllIndexRewards)
        end
    end,
})

FarmTab:CreateToggle({
    Name = "Quest Rewards",
    Icon = "scroll",
    IconColor = Aozora.Colors.teal,
    Desc = L("達成したクエストを自動で受け取る"),
    CurrentValue = false,
    Flag = "AutoCollectQuests",
    Callback = function(v)
        Farm.QuestsEnabled = v
        if v then
            task.spawn(claimAllQuests)
        end
    end,
})

FarmTab:CreateButton({
    Name = "Claim All Now",
    Icon = "check-check",
    IconColor = Aozora.Colors.blue,
    Desc = L("図鑑とクエストの報酬を今すぐ受け取る"),
    Callback = function()
        task.spawn(function()
            local index = claimAllIndexRewards()
            local quests = claimAllQuests()
            notify({
                Title = "Rewards",
                Content = string.format("index: %d requests  ·  quests: %d claimed", index, quests),
                Type = "Success",
                Duration = 2.5,
            })
        end)
    end,
})

FarmTab:CreateLabel({
    Text = "...",
    Update = function()
        local data = getPlayerData()
        local discovered = 0
        if data and data.Pets and data.Pets.Index then
            for _ in pairs(data.Pets.Index) do discovered = discovered + 1 end
        end
        return string.format(L("図鑑 %d 種  ·  受け取れるクエスト %d"), discovered, #getClaimableQuests())
    end,
    UpdateRate = 1,
})

-- ---- Islands ------------------------------------------------------------
FarmTab:CreateSection({ Name = "Islands", Icon = "map" })
local IU = Extra.Islands
local islandCard = FarmTab:CreateParagraph({ Title = "○ off", Content = L("次の島を自動で解放します。") })
live(1, function()
    local data = getPlayerData()
    local done, total = 0, 0
    for _, entry in ipairs(IU.List()) do
        total = total + 1
        if data and IU.IsUnlocked(data, entry) then done = done + 1 end
    end
    local nxt = data and IU.Next(data)
    local line = L("全部解放済み")
    if nxt then
        local have, unit = IU.Balance(data, nxt)
        if IU.Method == "Climb" and nxt.Kind ~= "World" then
            line = string.format(L("次: %s  ·  雲を登って無料で解放"), nxt.Name)
        else
            line = string.format(L("次: %s  ·  %s / %s %s"), nxt.Name, formatNumber(have), formatNumber(nxt.Price), unit)
        end
    end
    local title = IU.Enabled and ("● " .. tostring(IU.Status)) or "○ off"
    local content = string.format(L("%s\n解放済み %d / %d  ·  このセッションで %d 個%s"), line, done, total, IU.Unlocked,
        IU.Last and (L("  ·  最後: ") .. IU.Last) or "")
    return function() islandCard:Set({ Title = title, Content = content }) end
end)
FarmTab:CreateToggle({
    Name = "Auto Island Unlocker", Icon = "map", IconColor = Aozora.Colors.green, CurrentValue = false, Flag = "AutoIslandUnlock",
    Desc = L("雲を登って島を無料で解放"),
    Callback = function(v) IU.Enabled = v if v then IU.Status = L("準備中") end end,
})
local iuMore = FarmTab:CreateCollapsible({ Name = "island options", Open = false })
iuMore:CreateCheckbox({ Name = "Unlock Time Rift (World 2)", Icon = "orbit", IconColor = Aozora.Colors.purple, CurrentValue = true, Flag = "IslandUnlockWorld",
    Callback = function(v) IU.World = v end })
iuMore:CreateCheckbox({ Name = "Unlock World 2 Islands", Icon = "map", IconColor = Aozora.Colors.blue, CurrentValue = true, Flag = "IslandUnlockRift",
    Callback = function(v) IU.Rift = v end })
iuMore:CreateSegment({ Name = "Method", Icon = "footprints", IconColor = Aozora.Colors.blue, Options = { "Climb", "Buy Portal", "Buy Direct" },
    CurrentOption = "Climb", Flag = "IslandUnlockMethod2",
    Desc = L("Climb: 無料 / Buy: お金で解放"),
    Callback = function(v)
        if v == "Buy Direct" then IU.Method = "Direct" elseif v == "Buy Portal" then IU.Method = "Walk" else IU.Method = "Climb" end
    end })
iuMore:CreateSlider({ Name = "Climb Speed", Icon = "arrow-up", IconColor = Aozora.Colors.gray, Range = { 20, 200 }, Increment = 5, Suffix = "",
    CurrentValue = 50, Flag = "IslandUnlockClimbSpeed", Desc = L("登る速さ"),
    Callback = function(v) IU.ClimbSpeed = tonumber(v) or 50 end })
iuMore:CreateSlider({ Name = "Tween Speed", Icon = "wind", IconColor = Aozora.Colors.gray, Range = { 30, 300 }, Increment = 10, Suffix = "",
    CurrentValue = 80, Flag = "IslandUnlockSpeed", Desc = L("ポータルへ行く速さ"), Callback = function(v) IU.TweenSpeed = tonumber(v) or 80 end })
iuMore:CreateCheckbox({ Name = "Tween All The Way", Icon = "route", IconColor = Aozora.Colors.gray, CurrentValue = false, Flag = "IslandUnlockTweenAll",
    Callback = function(v) IU.TweenAll = v end })
iuMore:CreateCheckbox({ Name = "Come Back After", Icon = "undo-2", IconColor = Aozora.Colors.teal, CurrentValue = true, Flag = "IslandUnlockReturn",
    Callback = function(v) IU.ReturnAfter = v end })

local intervals = FarmTab:CreateCollapsible({ Name = "check intervals", Open = false })
intervals:CreateSlider({
    Name = "Index Check", Icon = "timer", IconColor = Aozora.Colors.gray,
    Range = { 2, 20 }, Increment = 1, Suffix = "s", CurrentValue = 5, Flag = "ClaimIndexInterval",
    Callback = function(v) Farm.IndexInterval = v end,
})
intervals:CreateSlider({
    Name = "Quest Check", Icon = "timer", IconColor = Aozora.Colors.gray,
    Range = { 0.5, 5 }, Increment = 0.5, Suffix = "s", CurrentValue = 1, Flag = "QuestCheckInterval",
    Callback = function(v) Farm.QuestInterval = v end,
})
end)

-- ========================================================================
-- Skills: Gem で Skill Tree のノードを自動で解放する
-- ========================================================================
run(function()
local SkillTab = Window:CreateTab({ Name = "Skills", Desc = "skill tree (gems)", Icon = "git-branch" })

local HOW_TO = L("Gem でスキルツリーを自動で解放します。\n")
    .. L("買えるものから順に買います。")

local statusCard = SkillTab:CreateParagraph({ Title = "○ off", Content = HOW_TO })
local progress = SkillTab:CreateProgress({
    Name = "Unlocked",
    Icon = "git-branch",
    IconColor = Aozora.Colors.green,
    CurrentValue = 0,
    Color = Aozora.Colors.green,
    Format = function() return Skill.ProgressText or "-" end,
})

live(1, function()
    local info = Skill.Describe and Skill.Describe() or { ok = false, reason = "loading" }
    local title, content, frac
    if not info.ok then
        title, content, frac = "! " .. tostring(info.reason), HOW_TO, 0
    else
        frac = info.total > 0 and info.owned / info.total or 0
        Skill.ProgressText = string.format("%d / %d", info.owned, info.total)
        title = string.format("%s  ·  gems %s%s", Skill.Enabled and "● auto buying" or "○ off", formatNumber(info.gems),
            (info.riftGems or 0) > 0 and ("  ·  rift gems " .. formatNumber(info.riftGems)) or "")
        local lines = {}
        if info.nextBuyable then
            table.insert(lines, string.format(L("次に買う: %s (%s %s)"), info.nextBuyable.Display, formatNumber(info.nextBuyable.Price),
                info.nextBuyable.Currency == "RiftGems" and "rift gems" or "gems"))
        elseif info.nextItem then
            local n = info.nextItem
            if n.Blocked then
                table.insert(lines, string.format(L("次: %s  ·  %s"), n.Display, n.Blocked))
            else
                table.insert(lines, string.format(L("次: %s (%s gems)  ·  あと %s"), n.Display, formatNumber(n.Price), formatNumber(math.max(0, n.Price - info.budget))))
            end
        else
            table.insert(lines, L("選んだ条件のノードは全部解放済み"))
        end
        table.insert(lines, string.format(L("状況: %s"), tostring(Skill.Status or "idle")))
        table.insert(lines, string.format(L("このセッションで %d 個解放%s"), Skill.Bought, Skill.LastBought and (L("  ·  最後: ") .. Skill.LastBought) or ""))
        content = table.concat(lines, "\n")
    end
    return function()
        statusCard:Set({ Title = title, Content = content })
        progress:Set(frac, true)
    end
end)

-- ---- 自動で買う ----------------------------------------------------------
SkillTab:CreateSection({ Name = "Auto Buy", Icon = "gem" })

Skill.Toggle = SkillTab:CreateToggle({
    Name = "Auto Skill Tree",
    Icon = "git-branch",
    IconColor = Aozora.Colors.green,
    Desc = L("Gem がたまったら自動で解放"),
    CurrentValue = false,
    Flag = "AutoSkillTreeEnabled",
    Callback = function(v)
        Skill.Enabled = v
    end,
})

SkillTab:CreateSegment({
    Name = "Order",
    Icon = "arrow-down-wide-narrow",
    IconColor = Aozora.Colors.blue,
    Desc = L("安い順 / おすすめ順"),
    Options = { "Cheapest", "Recommended" },
    CurrentOption = "Cheapest",
    Flag = "SkillTreeOrder",
    Callback = function(v)
        Skill.Order = v
    end,
})

SkillTab:CreateButton({
    Name = "Buy Now",
    Icon = "check-check",
    IconColor = Aozora.Colors.green,
    Style = "Primary",
    Desc = L("今買えるものを全部解放"),
    Callback = function()
        task.spawn(function()
            local ok, bought, names = pcall(Skill.BuyPass, 30)
            if ok and bought > 0 then
                notify({ Title = "Skill Tree", Content = string.format(L("%d 個解放: %s"), bought, table.concat(names, ", ")), Type = "Success", Duration = 4 })
            else
                notify({ Title = "Skill Tree", Content = tostring(Skill.Status or L("解放できるものがありません")), Type = "Info", Duration = 3 })
            end
        end)
    end,
})

-- ---- 何を買うか ----------------------------------------------------------
SkillTab:CreateSection({ Name = "What to Buy", Icon = "filter" })

local TREE_OPTIONS = { "Main", "Clicking", "Pets", "Eggs", "Fishing", "Time Rift" }
SkillTab:CreateDropdown({
    Name = "Trees",
    Icon = "network",
    IconColor = Aozora.Colors.teal,
    Desc = L("買う木"),
    Options = TREE_OPTIONS,
    MultipleOptions = true,
    CurrentOption = TREE_OPTIONS,
    Flag = "SkillTreeTrees2",
    Callback = function(list)
        if type(list) ~= "table" then return end
        local map = {}
        for _, name in ipairs(TREE_OPTIONS) do map[name] = false end
        for _, name in ipairs(list) do map[name] = true end
        Skill.Trees = map
    end,
})

local GROUP_OPTIONS = {
    "Features", "Click Power", "Criticals", "Auto Clicker", "Pet Power", "Pet XP",
    "Enchant Luck", "Egg Luck", "Golden / Rainbow", "Hatch Speed", "Rebirth Gems", "Fishing", "Offline Hatch",
}
SkillTab:CreateDropdown({
    Name = "Effects",
    Icon = "sparkles",
    IconColor = Aozora.Colors.purple,
    Desc = L("買う効果"),
    Options = GROUP_OPTIONS,
    MultipleOptions = true,
    CurrentOption = GROUP_OPTIONS,
    Flag = "SkillTreeEffects2",
    Callback = function(list)
        if type(list) ~= "table" then return end
        local map = {}
        for _, name in ipairs(GROUP_OPTIONS) do map[name] = false end
        for _, name in ipairs(list) do map[name] = true end
        Skill.Groups = map
    end,
})

SkillTab:CreateToggle({
    Name = "Unlock Paths Too",
    Icon = "route",
    IconColor = Aozora.Colors.orange,
    Desc = L("途中のノードも買う"),
    CurrentValue = true,
    Flag = "SkillTreeBuyPaths",
    Callback = function(v)
        Skill.BuyPaths = v
    end,
})

-- ---- Gem の使い方 --------------------------------------------------------
SkillTab:CreateSection({ Name = "Gem Limits", Icon = "piggy-bank" })

-- "1.5m" / "250k" / "2b" / "1000" のような書き方を数字にする
local SUFFIX = { k = 1e3, m = 1e6, b = 1e9, t = 1e12, qa = 1e15 }
local function parseAmount(text)
    text = string.lower(tostring(text or "")):gsub("[%s,]", "")
    if text == "" then return 0 end
    local num, suf = string.match(text, "^([%d%.]+)(%a*)$")
    num = tonumber(num)
    if not num then return nil end
    if suf ~= "" then
        if not SUFFIX[suf] then return nil end
        num = num * SUFFIX[suf]
    end
    return math.floor(num)
end

SkillTab:CreateInput({
    Name = "Keep Gems",
    Icon = "shield",
    IconColor = Aozora.Colors.indigo,
    Desc = L("残しておく Gem (例: 500k)"),
    PlaceholderText = "0",
    Flag = "SkillTreeReserve",
    Callback = function(text)
        local v = parseAmount(text)
        if v then
            Skill.Reserve = v
        else
            notify({ Title = "Skill Tree", Content = L("数字で入れてください (例: 500k / 2m)"), Type = "Warning", Duration = 3 })
        end
    end,
})

SkillTab:CreateInput({
    Name = "Max Price",
    Icon = "badge-dollar-sign",
    IconColor = Aozora.Colors.orange,
    Desc = L("これより高い物は買わない (0 = 上限なし)"),
    PlaceholderText = "no limit",
    Flag = "SkillTreeMaxPrice",
    Callback = function(text)
        local v = parseAmount(text)
        if v then
            Skill.MaxPrice = v
        else
            notify({ Title = "Skill Tree", Content = L("数字で入れてください (例: 10m)"), Type = "Warning", Duration = 3 })
        end
    end,
})

-- ---- この先の予定 --------------------------------------------------------
local planFold = SkillTab:CreateSection({ Name = "Upcoming", Collapsible = true, Open = false })
local planCard = planFold:CreateParagraph({ Title = "next skills", Content = "..." })
live(2, function()
    local info = Skill.Describe and Skill.Describe()
    local text = "..."
    if info and info.ok then
        local rows = {}
        for i = 1, math.min(8, #info.list) do
            local item = info.list[i]
            local mark
            if item.Blocked then
                mark = "🔒 " .. item.Blocked
            elseif (Skill.MaxPrice or 0) > 0 and item.Price > Skill.MaxPrice then
                mark = L("上限より高い")
            elseif item.Price <= info.budget then
                mark = L("✓ 買える")
            else
                mark = L("あと ") .. formatNumber(item.Price - info.budget)
            end
            table.insert(rows, string.format("%d. %s  ·  %s gems  ·  %s  ·  %s", i, item.Display, formatNumber(item.Price), item.Tree, mark))
        end
        text = #rows > 0 and table.concat(rows, "\n") or L("選んだ条件のノードは全部解放済み")
    end
    return function()
        planCard:Set({ Title = "next skills", Content = text })
    end
end)

local more = SkillTab:CreateCollapsible({ Name = "advanced", Open = false })
more:CreateToggle({
    Name = "Notify on Unlock", Icon = "bell", IconColor = Aozora.Colors.yellow, CurrentValue = true, Flag = "SkillTreeNotify",
    Desc = L("解放したら通知"),
    Callback = function(v) Skill.NotifyOnBuy = v end,
})
more:CreateSlider({
    Name = "Check Every", Icon = "timer", IconColor = Aozora.Colors.gray,
    Range = { 1, 10 }, Increment = 0.5, Suffix = "s", CurrentValue = 2, Flag = "SkillTreeInterval",
    Callback = function(v) Skill.Interval = v end,
})
end)
-- ========================================================================
-- Bonus: Tap Chest の自動受け取り / Shrine の加護を自動で選ぶ
-- ========================================================================
run(function()
local BonusTab = Window:CreateTab({ Name = "Bonus", Desc = "tap chests · shrine", Icon = "gift" })

-- ---- Tap Chest ---------------------------------------------------------
BonusTab:CreateSection({ Name = "Tap Chest", Icon = "package-open" })

local chestCard = BonusTab:CreateParagraph({
    Title = "○ off",
    Content = L("Sky Island と Desert の Tap Chest を自動で受け取ります。"),
})
live(1, function()
    local title = string.format(L("%s  ·  このセッションで %d 回 / %s coins"),
        Claims.ChestEnabled and "● auto claim" or "○ off", Claims.ChestCount, formatNumber(Claims.ChestCoins))
    local content = (Claims.ChestText and Claims.ChestText() or "") .. L("\n状況: ") .. tostring(Claims.ChestStatus)
    return function()
        chestCard:Set({ Title = title, Content = content })
    end
end)

BonusTab:CreateToggle({
    Name = "Auto Claim Tap Chest",
    Icon = "package-open",
    IconColor = Aozora.Colors.yellow,
    Desc = L("受け取れる時にチェストへ行く"),
    CurrentValue = false,
    Flag = "AutoClaimTapChest",
    Callback = function(v)
        Claims.ChestEnabled = v
    end,
})

BonusTab:CreateToggle({
    Name = "Come Back After",
    Icon = "undo-2",
    IconColor = Aozora.Colors.teal,
    Desc = L("終わったら元の場所へ戻る"),
    CurrentValue = true,
    Flag = "TapChestReturn",
    Callback = function(v)
        Claims.ChestReturn = v
    end,
})

BonusTab:CreateButton({
    Name = "Claim Now",
    Icon = "check-check",
    IconColor = Aozora.Colors.green,
    Desc = L("今すぐ受け取る"),
    Callback = function()
        task.spawn(function()
            Claims.ClaimAllChests(Claims.ChestReturn, true)
        end)
    end,
})

local chestMore = BonusTab:CreateCollapsible({ Name = "chest options", Open = false })
chestMore:CreateToggle({
    Name = "Notify", Icon = "bell", IconColor = Aozora.Colors.yellow, CurrentValue = true, Flag = "TapChestNotify",
    Desc = L("受け取ったら通知"),
    Callback = function(v) Claims.NotifyChest = v end,
})

-- ---- Shrine ------------------------------------------------------------
BonusTab:CreateSection({ Name = "Shrine", Icon = "sparkle" })

local shrineCard = BonusTab:CreateParagraph({
    Title = "○ off",
    Content = L("Autumn の Shrine で加護を自動で選びます。\n")
        .. L("付けている時間で Tier が上がります (10 分 / 25 分)。"),
})
live(1, function()
    local title = Claims.ShrineEnabled and ("● auto  ·  " .. tostring(Claims.ShrineChoice)) or "○ off"
    local content = (Claims.ShrineText and Claims.ShrineText() or "") .. L("\n状況: ") .. tostring(Claims.ShrineStatus)
    return function()
        shrineCard:Set({ Title = title, Content = content })
    end
end)

BonusTab:CreateToggle({
    Name = "Auto Shrine",
    Icon = "sparkle",
    IconColor = Aozora.Colors.purple,
    Desc = L("加護が無い時に選びに行く"),
    CurrentValue = false,
    Flag = "AutoShrineEnabled",
    Callback = function(v)
        Claims.ShrineEnabled = v
    end,
})

BonusTab:CreateSegment({
    Name = "Blessing",
    Icon = "sliders-horizontal",
    IconColor = Aozora.Colors.blue,
    Desc = L("Luck: 運 / Golden: Golden 確率 / Auto: クリック速度"),
    Options = { "Luck", "Golden", "AutoClicker" },
    CurrentOption = "Luck",
    Flag = "ShrineBlessingChoice",
    Callback = function(v)
        Claims.ShrineChoice = v
    end,
})

BonusTab:CreateToggle({
    Name = "Switch If Different",
    Icon = "repeat",
    IconColor = Aozora.Colors.orange,
    Desc = L("違う加護なら変える (Tier は I に戻る)"),
    CurrentValue = false,
    Flag = "ShrineSwitch",
    Callback = function(v)
        Claims.ShrineSwitch = v
    end,
})

BonusTab:CreateButton({
    Name = "Choose Now",
    Icon = "check-check",
    IconColor = Aozora.Colors.green,
    Desc = L("今すぐ選ぶ"),
    Callback = function()
        task.spawn(function()
            local current = Claims.CurrentBlessing()
            if current == Claims.ShrineChoice then
                notify({ Title = "Shrine", Content = L("もうその加護が付いています"), Type = "Info", Duration = 2.5 })
                return
            end
            Claims.ShrineStatus = L("Shrine へ移動中...")
            local ok, reason = Claims.ChooseBlessing(Claims.ShrineChoice, Claims.ShrineReturn)
            Claims.ShrineStatus = ok and L("加護を選びました") or (L("選べませんでした: ") .. tostring(reason))
            notify({
                Title = "Shrine",
                Content = ok and L("加護を選びました") or (L("選べませんでした: ") .. tostring(reason)),
                Type = ok and "Success" or "Warning",
                Duration = 3,
            })
        end)
    end,
})

local shrineMore = BonusTab:CreateCollapsible({ Name = "shrine options", Open = false })
shrineMore:CreateToggle({
    Name = "Come Back After", Icon = "undo-2", IconColor = Aozora.Colors.teal, CurrentValue = true, Flag = "ShrineReturn",
    Desc = L("終わったら元の場所へ戻る"),
    Callback = function(v) Claims.ShrineReturn = v end,
})

-- ---- Shiny Stars --------------------------------------------------------
BonusTab:CreateSection({ Name = "Shiny Stars", Icon = "star" })
local ST = Extra.Stars
local starCard = BonusTab:CreateParagraph({ Title = "○ off", Content = L("島に隠れた Shiny Star を集めます。") })
live(2, function()
    local have, total = ST.Counts()
    local title = ST.Enabled and ("● " .. tostring(ST.Status)) or "○ off"
    local content = string.format(L("この世界の星: %d / %d  ·  このセッションで %d 個"), have, total, ST.Collected)
    return function() starCard:Set({ Title = title, Content = content }) end
end)
BonusTab:CreateToggle({
    Name = "Auto Shiny Stars", Icon = "star", IconColor = Aozora.Colors.yellow, CurrentValue = false, Flag = "AutoShinyStars",
    Desc = L("島を回って星を拾う"),
    Callback = function(v) ST.Enabled = v if v then ST.Failed = {} ST.Status = L("準備中") end end,
})
local stMore = BonusTab:CreateCollapsible({ Name = "shiny star options", Open = false })
stMore:CreateCheckbox({ Name = "Search All Islands", Icon = "map", IconColor = Aozora.Colors.blue, CurrentValue = true, Flag = "ShinyStarsSearch",
    Callback = function(v) ST.SearchIslands = v end })
stMore:CreateCheckbox({ Name = "Come Back After", Icon = "undo-2", IconColor = Aozora.Colors.teal, CurrentValue = true, Flag = "ShinyStarsReturn",
    Callback = function(v) ST.ReturnAfter = v end })
stMore:CreateSlider({ Name = "Check Every", Icon = "timer", IconColor = Aozora.Colors.gray, Range = { 1, 30 }, Increment = 1, Suffix = " min",
    CurrentValue = 5, Flag = "ShinyStarsInterval", Callback = function(v) ST.Interval = (tonumber(v) or 5) * 60 end })

-- ---- Lucky Ducky --------------------------------------------------------
BonusTab:CreateSection({ Name = "Lucky Ducky", Icon = "bird" })
local duckCard = BonusTab:CreateParagraph({ Title = "○ off", Content = L("アヒルを自動で受け取ります。") })
live(2, function()
    local D = Extra.Ducky
    local title = D.Enabled and ("● " .. tostring(D.Status)) or "○ off"
    local nextIn = math.max(0, 905 - (os.clock() - (D.LastNudge or 0)))
    local content = string.format(L("出てきた %d  ·  受け取った %d  ·  次に呼ぶまで %d:%02d"), D.Seen or 0, D.Claimed,
        math.floor(nextIn / 60), math.floor(nextIn % 60))
    return function() duckCard:Set({ Title = title, Content = content }) end
end)
BonusTab:CreateToggle({
    Name = "Auto Lucky Ducky", Icon = "bird", IconColor = Aozora.Colors.yellow, CurrentValue = false, Flag = "AutoLuckyDucky",
    Desc = L("15 分ごとに呼んで受け取る"),
    Callback = function(v) Extra.Ducky.Enabled = v end,
})
end)
-- ========================================================================
-- Minigames: Pet Defense / Fishing / Dig を 1 つのタブにまとめる
-- ========================================================================
local Minigame = { Panels = {}, Current = "Pet Defense" }
run(function()
    Minigame.Tab = Window:CreateTab({ Name = "Minigames", Desc = "pet defense · fishing · dig", Icon = "gamepad-2" })
    Minigame.Tab:CreateSegment({
        Name = "Game", Icon = "layout-grid", IconColor = Aozora.Colors.blue,
        Options = { "Pet Defense", "Fishing", "Dig" }, CurrentOption = "Pet Defense", Flag = "MinigamePanel",
        Callback = function(v)
            if type(v) == "string" then Minigame.Current = v end
            for name, p in pairs(Minigame.Panels) do
                pcall(function() p:SetVisible(name == Minigame.Current) end)
            end
        end,
    })
    -- 各ゲームの中身はここに作る (タブと同じ要素が使える)
    Minigame.Panel = function(name, title)
        local p = Minigame.Tab:CreateCollapsible({ Name = title, Open = true })
        Minigame.Panels[name] = p
        if name ~= Minigame.Current then pcall(function() p:SetVisible(false) end) end
        return p
    end
end)

-- ========================================================================
-- Defense: Pet Defense (闘技場のウェーブ防衛) を自動で遊ぶ
-- ========================================================================
run(function()
local DefTab = Minigame.Panel("Pet Defense", "🛡️ Pet Defense")

local HOW_TO = L("Pet Defense を自動で遊びます。\n")
    .. L("攻撃・クリティカル・回収・Relic まで自動。")

local statusCard = DefTab:CreateParagraph({ Title = "○ off", Content = HOW_TO })
live(0.5, function()
    local title, content
    local n, golden = 0, 0
    if Defense.EnemyCount then n, golden = Defense.EnemyCount() end
    if Defense.Active then
        title = string.format(L("● Wave %d  ·  ♥ %d  ·  敵 %d%s"), Defense.Wave, Defense.Hearts, n, golden > 0 and string.format(" (golden %d)", golden) or "")
    elseif Defense.AutoStart then
        local wait = math.max(0, math.floor((Defense.CooldownUntil or 0) - os.clock()))
        title = wait > 0 and string.format(L("● 待機中  ·  あと %d:%02d"), math.floor(wait / 60), wait % 60) or "● auto"
    else
        title = Defense.AutoAttack and L("○ 待機中") or "○ off"
    end
    content = table.concat({
        L("状況: ") .. tostring(Defense.Status),
        string.format(L("このセッション: %d 回  ·  最高 Wave %d  ·  倒した %d  ·  拾った %d"),
            Defense.Runs, Defense.BestThisSession, Defense.Kills, Defense.Drops),
        "Relic: " .. tostring(Defense.LastRelic or "-"),
    }, "\n")
    return function()
        statusCard:Set({ Title = title, Content = content })
    end
end)

-- ---- メイン --------------------------------------------------------------
DefTab:CreateSection({ Name = "Auto Play", Icon = "shield" })

DefTab:CreateToggle({
    Name = "Auto Pet Defense",
    Icon = "repeat",
    IconColor = Aozora.Colors.green,
    Desc = L("始める → 遊ぶ → 受け取る をくり返す"),
    CurrentValue = false,
    Flag = "AutoPetDefense",
    Callback = function(v)
        Defense.AutoStart = v
        if v then
            -- 自動で回す時は攻撃も必ず ON
            Defense.AutoAttack = true
            if Defense.AttackToggle and Defense.AttackToggle.Set then
                pcall(function() Defense.AttackToggle:Set(true) end)
            end
        end
    end,
})

Defense.AttackToggle = DefTab:CreateToggle({
    Name = "Auto Attack",
    Icon = "swords",
    IconColor = Aozora.Colors.orange,
    Desc = L("遊んでいる間は自動で攻撃"),
    CurrentValue = true,
    Flag = "PetDefenseAttack",
    Callback = function(v)
        Defense.AutoAttack = v
    end,
})

DefTab:CreateSlider({
    Name = "Leave at Wave",
    Icon = "flag",
    IconColor = Aozora.Colors.blue,
    Desc = L("このウェーブで抜ける (0 = 最後まで)"),
    Range = { 0, 100 },
    Increment = 1,
    Suffix = "",
    CurrentValue = 0,
    Flag = "PetDefenseLeaveWave",
    Callback = function(v)
        Defense.LeaveAtWave = math.floor(tonumber(v) or 0)
    end,
})

DefTab:CreateDropdown({
    Name = "Relic",
    Icon = "gem",
    IconColor = Aozora.Colors.purple,
    Desc = L("Relic の選び方"),
    Options = { "Best Tier", "Click Multiplier", "Hatch Speed", "Secret Luck", "Always New", "Always Keep", "Manual" },
    CurrentOption = "Best Tier",
    Flag = "PetDefenseRelic",
    Callback = function(v)
        if type(v) == "string" then Defense.RelicMode = v end
    end,
})

-- ---- その場で使うボタン ------------------------------------------------------
DefTab:CreateSection({ Name = "Actions", Icon = "mouse-pointer-click" })

DefTab:CreateButton({
    Name = "Start Now",
    Icon = "play",
    IconColor = Aozora.Colors.green,
    Style = "Primary",
    Desc = L("今すぐ 1 回遊ぶ"),
    Callback = function()
        task.spawn(function()
            if Defense.Active then
                notify({ Title = "Pet Defense", Content = L("もう遊んでいます"), Type = "Info", Duration = 2 })
                return
            end
            Defense.AutoAttack = true
            local ok, info = Defense.StartRun()
            if ok then
                Defense.Status = L("プレイ中")
            elseif type(info) == "number" then
                Defense.CooldownUntil = os.clock() + info
                notify({ Title = "Pet Defense", Content = string.format(L("あと %d:%02d で遊べます"), math.floor(info / 60), math.floor(info) % 60), Type = "Warning", Duration = 3 })
            else
                notify({ Title = "Pet Defense", Content = L("開始できませんでした: ") .. tostring(info), Type = "Error", Duration = 3 })
            end
        end)
    end,
})

DefTab:CreateButton({
    Name = "Leave Run",
    Icon = "log-out",
    IconColor = Aozora.Colors.red,
    Desc = L("今のゲームを抜ける"),
    Callback = function()
        task.spawn(Defense.LeaveRun)
    end,
})

DefTab:CreateButton({
    Name = "Claim Reward",
    Icon = "gift",
    IconColor = Aozora.Colors.yellow,
    Desc = L("Relic を受け取る"),
    Callback = function()
        task.spawn(function() Defense.ClaimReward(true) end)
    end,
})

-- ---- 細かい設定 (普段は閉じておく) -------------------------------------------
local more = DefTab:CreateCollapsible({ Name = "advanced", Open = false })
more:CreateToggle({
    Name = "Auto Critical", Icon = "zap", IconColor = Aozora.Colors.yellow, CurrentValue = true, Flag = "PetDefenseCrit",
    Desc = L("4 秒ごとに 10 倍ダメージ"),
    Callback = function(v) Defense.AutoCrit = v end,
})
more:CreateToggle({
    Name = "Collect Drops", Icon = "magnet", IconColor = Aozora.Colors.teal, CurrentValue = true, Flag = "PetDefenseDrops",
    Desc = L("落ちた物をすぐ拾う"),
    Callback = function(v) Defense.CollectDrops = v end,
})
more:CreateToggle({
    Name = "Hunt Golden Pets", Icon = "star", IconColor = Aozora.Colors.yellow, CurrentValue = true, Flag = "PetDefenseGolden",
    Desc = L("余裕がある時は Golden を狙う"),
    Callback = function(v) Defense.HuntGolden = v end,
})
more:CreateToggle({
    Name = "Come Back After", Icon = "undo-2", IconColor = Aozora.Colors.teal, CurrentValue = true, Flag = "PetDefenseReturn",
    Desc = L("終わったら元の場所へ戻る"),
    Callback = function(v) Defense.ReturnAfter = v end,
})
more:CreateSlider({
    Name = "Attack Interval", Icon = "timer", IconColor = Aozora.Colors.gray,
    Desc = L("0.14s が最速"),
    Range = { 0.12, 0.3 }, Increment = 0.01, Suffix = "s", CurrentValue = 0.14, Flag = "PetDefenseInterval",
    Callback = function(v) Defense.AttackInterval = v end,
})
end)
-- ========================================================================
-- Fishing: Heaven Falls の釣りを自動で回す
-- ========================================================================
run(function()
local FishTab = Minigame.Panel("Fishing", "🎣 Fishing  ·  Heaven Falls")

-- エサ (表示名 ↔ キー)。FishingConfig が読めない時はゲームの初期値
local BAIT_NAMES, BAIT_KEY = {}, {}
run(function()
    local order = Mod.FishingConfig and Mod.FishingConfig.BaitOrder
        or { "LuckyWorm", "Worm", "Cricket", "Shrimp", "Firefly", "GoldenWorm", "RainbowSquid", "Eyeball" }
    for _, key in ipairs(order) do
        local bait = Mod.FishingConfig and Mod.FishingConfig.Baits[key]
        local name = bait and bait.Name or key
        table.insert(BAIT_NAMES, name)
        BAIT_KEY[name] = key
    end
end)
local SHOP_BAITS = {}
for _, name in ipairs(BAIT_NAMES) do
    if BAIT_KEY[name] ~= "LuckyWorm" and BAIT_KEY[name] ~= "Eyeball" then table.insert(SHOP_BAITS, name) end
end

local HOW_TO = L("Heaven Falls で自動で釣ります。\n")
    .. L("巻く・回収・エサ・投げるを必要な時だけ行います。")

local statusCard = FishTab:CreateParagraph({ Title = "○ off", Content = HOW_TO })
live(1, function()
    local title = Fishing.Enabled and ("● " .. tostring(Fishing.Status)) or "○ off"
    local body = Fishing.Describe and Fishing.Describe() or HOW_TO
    local content = table.concat({
        body,
        string.format(L("このセッション: 巻いた %d  ·  回収 %d  ·  投げた %d (いい場所 %d)  ·  買ったエサ %d"),
            Fishing.Reeled, Fishing.Collected, Fishing.Casts, Fishing.ZoneHits, Fishing.Bought),
        (Fishing.LastRing and (L("指輪: ") .. Fishing.LastRing) or nil) or (Fishing.LastBig and (L("大物: ") .. Fishing.LastBig) or ""),
    }, "\n")
    return function()
        statusCard:Set({ Title = title, Content = content })
    end
end)

-- ---- メイン --------------------------------------------------------------
FishTab:CreateSection({ Name = "Auto Fishing", Icon = "fish" })

FishTab:CreateToggle({
    Name = "Auto Fishing",
    Icon = "repeat",
    IconColor = Aozora.Colors.blue,
    Desc = L("必要な時だけ釣り場へ行く"),
    CurrentValue = false,
    Flag = "AutoFishing",
    Callback = function(v)
        Fishing.Enabled = v
        if not v then Fishing.Status = "idle" end
    end,
})

FishTab:CreateDropdown({
    Name = "Bait",
    Icon = "bug",
    IconColor = Aozora.Colors.green,
    Desc = L("使うエサ"),
    Options = { "Best Luck", "Fastest", "Save Rare" },
    CurrentOption = "Best Luck",
    Flag = "FishingBaitMode",
    Callback = function(v)
        if type(v) == "string" then Fishing.BaitMode = v end
    end,
})

FishTab:CreateDropdown({
    Name = "Fishing Ring",
    Icon = "gem",
    IconColor = Aozora.Colors.purple,
    Desc = L("指輪の選び方"),
    Options = { "Best", "Fishing Luck", "Catch Speed", "Bait Saver", "Variant Luck", "Always New", "Always Keep", "Manual" },
    CurrentOption = "Best",
    Flag = "FishingRingMode",
    Callback = function(v)
        if type(v) == "string" then Fishing.RingMode = v end
    end,
})

FishTab:CreateSlider({
    Name = "Keep Rods Loaded",
    Icon = "battery-charging",
    IconColor = Aozora.Colors.teal,
    Desc = L("竿 1 本のエサの数"),
    Range = { 10, 500 },
    Increment = 10,
    Suffix = "",
    CurrentValue = 50,
    Flag = "FishingLoadTarget",
    Callback = function(v)
        Fishing.LoadTarget = math.floor(tonumber(v) or 50)
    end,
})

-- ---- その場で使うボタン ------------------------------------------------------
FishTab:CreateSection({ Name = "Actions", Icon = "mouse-pointer-click" })

FishTab:CreateButton({
    Name = "Go Fish Now",
    Icon = "play",
    IconColor = Aozora.Colors.green,
    Style = "Primary",
    Desc = L("今すぐ 1 回作業する"),
    Callback = function()
        task.spawn(function()
            local ok, info = Fishing.Visit(true)
            if ok then
                notify({ Title = "Fishing", Content = string.format(L("作業しました (%s 件)"), tostring(info or 0)), Type = "Success", Duration = 2 })
            else
                notify({ Title = "Fishing", Content = info == "busy" and L("他の機能が移動中です") or (L("できませんでした: ") .. tostring(info)), Type = "Warning", Duration = 3 })
            end
        end)
    end,
})

FishTab:CreateButton({
    Name = "Claim Free Bait",
    Icon = "gift",
    IconColor = Aozora.Colors.yellow,
    Desc = L("無料の Lucky Worm を受け取る"),
    Callback = function()
        task.spawn(function()
            local remote = Fishing.Remotes.ClaimGift
            local res = remote and isolated(remote.InvokeServer, remote)
            local ok = type(res) == "table" and res.Success
            notify({ Title = "Fishing", Content = ok and L("受け取りました") or (L("受け取れません: ") .. tostring(type(res) == "table" and res.Error or L("まだ"))), Type = ok and "Success" or "Info", Duration = 2 })
        end)
    end,
})

-- ---- 細かい設定 (普段は閉じておく) -------------------------------------------
local more = FishTab:CreateCollapsible({ Name = "advanced", Open = false })
more:CreateToggle({
    Name = "Aim at Lucky Zones", Icon = "crosshair", IconColor = Aozora.Colors.orange, CurrentValue = true, Flag = "FishingAimZones",
    Desc = L("Rare / Golden / Lucky の場所を狙う"),
    Callback = function(v) Fishing.AimZones = v end,
})
more:CreateToggle({
    Name = "Auto Reel", Icon = "anchor", IconColor = Aozora.Colors.blue, CurrentValue = true, Flag = "FishingAutoReel",
    Desc = L("かかった魚を巻く"),
    Callback = function(v) Fishing.AutoReel = v end,
})
more:CreateSlider({
    Name = "Reel When Hooked", Icon = "list-ordered", IconColor = Aozora.Colors.blue,
    Desc = L("この数かかったら巻く"),
    Range = { 1, 3 }, Increment = 1, Suffix = "", CurrentValue = 1, Flag = "FishingReelAt",
    Callback = function(v) Fishing.ReelAt = math.floor(tonumber(v) or 1) end,
})
more:CreateToggle({
    Name = "Auto Collect Bowl", Icon = "package", IconColor = Aozora.Colors.teal, CurrentValue = true, Flag = "FishingAutoCollect",
    Desc = L("バケツを空にする"),
    Callback = function(v) Fishing.AutoCollect = v end,
})
more:CreateSlider({
    Name = "Collect At", Icon = "gauge", IconColor = Aozora.Colors.teal,
    Desc = L("この割合で回収 (0% で 1 匹から)"),
    Range = { 0, 100 }, Increment = 5, Suffix = "%", CurrentValue = 0, Flag = "FishingCollectAt2",
    Callback = function(v) Fishing.CollectAt = (tonumber(v) or 0) / 100 end,
})
more:CreateToggle({
    Name = "Auto Cast", Icon = "send", IconColor = Aozora.Colors.green, CurrentValue = true, Flag = "FishingAutoCast",
    Desc = L("空いた竿を投げる"),
    Callback = function(v) Fishing.AutoCast = v end,
})
more:CreateToggle({
    Name = "Keep Loaded", Icon = "battery-charging", IconColor = Aozora.Colors.teal, CurrentValue = true, Flag = "FishingKeepLoaded",
    Desc = L("エサを足し続ける"),
    Callback = function(v) Fishing.KeepLoaded = v end,
})
more:CreateDropdown({
    Name = "Don't Use Bait", Icon = "ban", IconColor = Aozora.Colors.red,
    Desc = L("使わないエサ"),
    Options = BAIT_NAMES, MultipleOptions = true, CurrentOption = {}, Flag = "FishingSkipBaits",
    Callback = function(list)
        if type(list) ~= "table" then return end
        local map = {}
        for _, name in ipairs(list) do
            if BAIT_KEY[name] then map[BAIT_KEY[name]] = false end
        end
        Fishing.UseBaits = map
    end,
})
more:CreateDropdown({
    Name = "Auto Buy Bait", Icon = "shopping-cart", IconColor = Aozora.Colors.yellow,
    Desc = L("ショップに出たら買う"),
    Options = SHOP_BAITS, MultipleOptions = true, CurrentOption = {}, Flag = "FishingBuyBaits",
    Callback = function(list)
        if type(list) ~= "table" then return end
        local map = {}
        for _, name in ipairs(list) do
            if BAIT_KEY[name] then map[BAIT_KEY[name]] = true end
        end
        Fishing.BuyBaits = map
    end,
})
more:CreateToggle({
    Name = "Auto Free Bait", Icon = "gift", IconColor = Aozora.Colors.yellow, CurrentValue = true, Flag = "FishingAutoGift",
    Desc = L("無料のエサを受け取る"),
    Callback = function(v) Fishing.AutoGift = v end,
})
more:CreateToggle({
    Name = "Come Back After", Icon = "undo-2", IconColor = Aozora.Colors.teal, CurrentValue = true, Flag = "FishingReturn",
    Desc = L("終わったら元の場所へ戻る"),
    Callback = function(v) Fishing.ReturnAfter = v end,
})
more:CreateSlider({
    Name = "Min Time Between Trips", Icon = "timer", IconColor = Aozora.Colors.gray,
    Desc = L("釣り場へ行く最短の間隔"),
    Range = { 5, 600 }, Increment = 5, Suffix = "s", CurrentValue = 30, Flag = "FishingInterval",
    Callback = function(v) Fishing.Interval = tonumber(v) or 30 end,
})
end)
-- ========================================================================
-- Break: チェスト・雲などを自動で壊す
-- ========================================================================
run(function()
local BreakTab = Window:CreateTab({ Name = "Break", Desc = "chests · clouds · breakables", Icon = "swords" })

local statusCard = BreakTab:CreateParagraph({
    Title = "○ off",
    Content = L("近くの壊せる物を自動で壊します。"),
})

local hpBar = BreakTab:CreateProgress({
    Name = "Target HP",
    Icon = "heart",
    IconColor = Aozora.Colors.red,
    CurrentValue = 0,
    Color = Aozora.Colors.red,
})

local CODE_TEXT = { IDLE = "searching", TRACKING = "flying to", BREAKING = "breaking", HOPPING = "hopping to" }
live(0.25, function()
    local title, content
    if not Chest.BreakEnabled then
        title = "○ off  ·  broken " .. Chest.BrokenCount
        content = L("近くの壊せる物を自動で壊します。")
    else
        local what = CODE_TEXT[Chest.StatusCode] or "searching"
        title = string.format("● %s %s", what, tostring(Chest.CurrentTargetName))
        content = string.format(L("距離 %d studs  ·  このセッションで %d 個壊した  ·  速度 %s"),
            math.floor(Chest.CurrentDist or 0), Chest.BrokenCount, tostring(Chest.SpeedPreset))
    end
    -- 対象と種類ごとの数 / 動く敵が出ている島
    local counts = {}
    for _, k in ipairs({ "Chest", "Mob", "Meteor", "Event", "Other" }) do
        if (Chest.KindCounts[k] or 0) > 0 then table.insert(counts, string.format("%s %d", k, Chest.KindCounts[k])) end
    end
    local ready = {}
    for _, island in ipairs({ "Sky Island", "Autumn", "Mushroom", "Desert", "Crystal Cave", "Shadow Realm", "Volcano" }) do
        if Chest.MobReadyOn and Chest.MobReadyOn(island) then table.insert(ready, island) end
    end
    content = content .. string.format(L("\n対象 %s%s  ·  Mob が出ている島: %s"), tostring(Chest.TargetMode),
        #counts > 0 and ("  ·  " .. table.concat(counts, " / ")) or "", #ready > 0 and table.concat(ready, ", ") or L("なし"))
    local frac = 0
    if Chest.BreakEnabled and (Chest.MaxHp or 0) > 0 then
        frac = math.clamp((Chest.CurrentHp or 0) / Chest.MaxHp, 0, 1)
    end
    return function()
        statusCard:Set({ Title = title, Content = content })
        hpBar:Set(frac, true)
    end
end)

-- ---- Controls ----------------------------------------------------------
BreakTab:CreateSection({ Name = "Controls", Icon = "swords" })

BreakTab:CreateToggle({
    Name = "Auto Break",
    Icon = "swords",
    IconColor = Aozora.Colors.orange,
    CurrentValue = false,
    Flag = "ChestBreakEnabled",
    Callback = function(v)
        Chest.BreakEnabled = v
        if not v then
            if currentTween then
                pcall(function() currentTween:Cancel() end)
                currentTween = nil
            end
            restoreCharacterCollisions()
            blacklistedTargets = {}
            Chest.StatusCode = "IDLE"
            Chest.StatusText = "Idle"
        end
    end,
})

BreakTab:CreateToggle({
    Name = "Island Hopper",
    Icon = "plane-takeoff",
    IconColor = Aozora.Colors.blue,
    Desc = L("近くに無い時は島を回る"),
    CurrentValue = true,
    Flag = "ChestIslandHopper",
    Callback = function(v)
        Chest.IslandHopper = v
    end,
})

local TweenSpeedSlider, TapDelaySlider = nil, nil
local PRESETS = { Safe = { 120, 0.04 }, Fast = { 200, 0.025 }, Hyper = { 260, 0.02 }, Max = { 340, 0.015 } }

BreakTab:CreateSegment({
    Name = "Speed",
    Icon = "gauge",
    IconColor = Aozora.Colors.teal,
    Desc = L("速さ"),
    Options = { "Safe", "Fast", "Hyper", "Max" },
    CurrentOption = "Fast",
    Flag = "ChestSpeedPreset",
    Callback = function(v)
        -- 昔の設定 ("Fast (200)" など) も読めるように先頭の単語で判定
        local key = type(v) == "string" and string.match(v, "^(%a+)") or "Fast"
        local p = PRESETS[key] or PRESETS.Fast
        Chest.SpeedPreset = key
        Chest.TweenSpeed, Chest.TapDelay = p[1], p[2]
        if TweenSpeedSlider and TweenSpeedSlider.Set then
            pcall(function() TweenSpeedSlider:Set(Chest.TweenSpeed, true) end)
        end
        if TapDelaySlider and TapDelaySlider.Set then
            pcall(function() TapDelaySlider:Set(Chest.TapDelay, true) end)
        end
    end,
})

BreakTab:CreateButton({
    Name = "Reset Count",
    Icon = "rotate-ccw",
    IconColor = Aozora.Colors.gray,
    Callback = function()
        Chest.BrokenCount = 0
    end,
})

-- ---- 細かい調整 (普段は閉じておく) -----------------------------------------
-- ---- 壊す対象 ------------------------------------------------------------
BreakTab:CreateSection({ Name = "Targets", Icon = "crosshair" })

local MOB_ISLANDS = { "Sky Island", "Autumn", "Mushroom", "Desert", "Crystal Cave", "Shadow Realm", "Volcano" }
local mobLabels, mobIslandOf = {}, {}
for _, island in ipairs(MOB_ISLANDS) do
    local title = nil
    for _, mob in pairs(Chest.MobTypes or {}) do
        if mob.Island == island then title = mob.Title end
    end
    local label = title and string.format("%s (%s)", island, title) or island
    table.insert(mobLabels, label)
    mobIslandOf[label] = island
end

BreakTab:CreateDropdown({
    Name = "Target Mode", Icon = "crosshair", IconColor = Aozora.Colors.orange,
    Options = { "All", "Chests Only", "Mobs Only", "Custom" }, CurrentOption = "All", Flag = "BreakTargetMode",
    Desc = L("Chest: 宝箱 / Mob: 動く敵"),
    Callback = function(v)
        if type(v) == "string" then
            Chest.TargetMode = v
            blacklistedTargets = {}
        end
    end,
})
BreakTab:CreateDropdown({
    Name = "Custom Types", Icon = "list-filter", IconColor = Aozora.Colors.gray,
    Options = { "Chest", "Mob", "Meteor", "Event", "Other" }, MultipleOptions = true,
    CurrentOption = { "Chest", "Mob", "Meteor", "Event", "Other" }, Flag = "BreakKinds",
    DependsOn = { Flag = "BreakTargetMode", Value = "Custom" },
    Callback = function(list)
        if type(list) ~= "table" then return end
        local map = {}
        for _, k in ipairs(list) do map[k] = true end
        Chest.Kinds = map
    end,
})
local tMore = BreakTab:CreateCollapsible({ Name = "target options", Open = false })
tMore:CreateDropdown({
    Name = "Mob Islands", Icon = "map", IconColor = Aozora.Colors.green, Options = mobLabels, MultipleOptions = true,
    CurrentOption = mobLabels, Flag = "BreakMobIslands", Desc = L("選んだ島の動く敵だけ壊す"),
    Callback = function(list)
        if type(list) ~= "table" then return end
        local map = {}
        for _, island in ipairs(MOB_ISLANDS) do map[island] = false end
        for _, label in ipairs(list) do
            if mobIslandOf[label] then map[mobIslandOf[label]] = true end
        end
        Chest.MobIslands = map
    end,
})
tMore:CreateSegment({
    Name = "Priority", Icon = "arrow-down-up", IconColor = Aozora.Colors.teal,
    Options = { "Nearest", "Mobs First", "Chests First", "Events First" }, CurrentOption = "Nearest", Flag = "BreakPriority",
    Callback = function(v) if type(v) == "string" then Chest.Priority = v end end,
})
tMore:CreateToggle({
    Name = "Only Islands With Mobs", Icon = "radar", IconColor = Aozora.Colors.blue, CurrentValue = true, Flag = "BreakSkipCooldown",
    Desc = L("敵がいる島だけ回る"),
    Callback = function(v) Chest.SkipCooldownMobs = v end,
})

local fine = BreakTab:CreateCollapsible({ Name = "fine tuning", Open = false })
TweenSpeedSlider = fine:CreateSlider({
    Name = "Move Speed", Icon = "wind", IconColor = Aozora.Colors.gray, Desc = L("studs / 秒"),
    Range = { 50, 400 }, Increment = 10, Suffix = "", CurrentValue = 200, Flag = "ChestTweenSpeed",
    Callback = function(v) Chest.TweenSpeed = v end,
})
TapDelaySlider = fine:CreateSlider({
    Name = "Hit Delay", Icon = "timer", IconColor = Aozora.Colors.gray, Desc = L("叩く間隔"),
    Range = { 0.01, 0.08 }, Increment = 0.005, Suffix = "s", CurrentValue = 0.025, Flag = "ChestTapDelay",
    Callback = function(v) Chest.TapDelay = v end,
})
fine:CreateSlider({
    Name = "Search Radius", Icon = "radar", IconColor = Aozora.Colors.gray, Desc = L("探す範囲"),
    Range = { 100, 2000 }, Increment = 50, Suffix = "", CurrentValue = 600, Flag = "ChestMaxDistance",
    Callback = function(v) Chest.MaxDistance = v end,
})
fine:CreateSlider({
    Name = "Next Delay", Icon = "hourglass", IconColor = Aozora.Colors.gray, Desc = L("壊してから次へ行くまで"),
    Range = { 0, 0.5 }, Increment = 0.02, Suffix = "s", CurrentValue = 0, Flag = "ChestDelayBetween",
    Callback = function(v) Chest.DelayBetween = v end,
})
fine:CreateSlider({
    Name = "Height", Icon = "arrow-up", IconColor = Aozora.Colors.gray, Desc = L("対象の上に浮く高さ"),
    Range = { 0, 8 }, Increment = 0.5, Suffix = "", CurrentValue = 3, Flag = "ChestOffsetHeight",
    Callback = function(v) Chest.OffsetHeight = v end,
})
fine:CreateSlider({
    Name = "Timeout", Icon = "clock", IconColor = Aozora.Colors.gray, Desc = L("1 つにかける最長時間"),
    Range = { 2, 15 }, Increment = 1, Suffix = "s", CurrentValue = 6, Flag = "ChestBreakTimeout",
    Callback = function(v) Chest.BreakTimeout = v end,
})
end)

-- ========================================================================
-- Hatch: 卵を開ける / 通知 / トラッカー
-- ========================================================================
run(function()
local HatchTab = Window:CreateTab({ Name = "Hatch", Desc = "eggs · alerts · tracker", Icon = "sparkles" })

HatchTab:CreateLabel({
    Text = "...",
    Update = function()
        local _, epm = getHatchSpeed()
        if Hatch.Enabled then
            return string.format("● hatching %s egg  ·  %s/min  ·  %s hatched",
                tostring(hatchTracker.targetEgg or "?"), formatNumber(epm), formatNumber(hatchTracker.totalHatched))
        end
        local nextEgg = Hatch.SelectedEgg
        if Hatch.Mode == "Auto Best" then
            local best = getBestAffordableEgg(Hatch.Count)
            nextEgg = best and best.Name or nextEgg
        end
        return string.format("○ idle  ·  next: %s egg  ·  %s hatched this session", tostring(nextEgg), formatNumber(hatchTracker.totalHatched))
    end,
    UpdateRate = 0.5,
})

-- ---- 卵 ----------------------------------------------------------------
HatchTab:CreateSection({ Name = "Eggs", Icon = "egg" })

Hatch.Toggle = HatchTab:CreateToggle({
    Name = "Auto Hatch",
    Icon = "sparkles",
    IconColor = Aozora.Colors.green,
    Desc = L("卵を自動で開ける"),
    CurrentValue = false,
    Flag = "AutoHatchEnabled",
    Callback = function(v)
        Hatch.Enabled = v
        if v then
            task.spawn(function()
                local targetEgg = nil
                if Hatch.Mode == "Auto Best" then
                    local best = getBestAffordableEgg(Hatch.Count)
                    if best then targetEgg = best.Name end
                else
                    targetEgg = Hatch.SelectedEgg
                end
                if targetEgg then
                    teleportToEgg(targetEgg)
                end
            end)
        end
    end,
})

HatchTab:CreateSegment({
    Name = "Egg",
    Icon = "sliders-horizontal",
    IconColor = Aozora.Colors.blue,
    Desc = L("Auto Best: 買える一番いい卵"),
    Options = { "Auto Best", "Selected Egg" },
    CurrentOption = "Auto Best",
    Flag = "HatchMode",
    Callback = function(v)
        Hatch.Mode = v
    end,
})

-- 解放卵一覧の生成
local initialEggs = getUnlockedEggs()
Hatch.LastEggCount = #initialEggs
local eggOptionList = {}
for _, egg in ipairs(initialEggs) do
    table.insert(eggOptionList, string.format("%s ($%s)", egg.Name, formatNumber(egg.Price)))
end
if #eggOptionList == 0 then
    table.insert(eggOptionList, "Basic ($100)")
end

-- Selected Egg の時だけ出る
EggDropdown = HatchTab:CreateDropdown({
    Name = "Target Egg",
    Icon = "egg",
    IconColor = Aozora.Colors.orange,
    Desc = L("解放済みの卵"),
    Options = eggOptionList,
    CurrentOption = eggOptionList[1],
    Flag = "TargetEgg",
    DependsOn = { Flag = "HatchMode", Value = "Selected Egg" },
    Callback = function(opt)
        if type(opt) == "string" then
            local eggName = opt:match("^([%w%s%-]+) %(")
            Hatch.SelectedEgg = eggName or opt
        end
    end,
})

HatchTab:CreateSegment({
    Name = "Hatch Count",
    Icon = "layers",
    IconColor = Aozora.Colors.teal,
    Desc = L("1 回に開ける数"),
    Options = { "1x", "3x", "8x" },
    CurrentOption = "1x",
    Flag = "HatchCount",
    Callback = function(v)
        if v == "8x" then
            Hatch.Count = 8
        elseif v == "3x" then
            Hatch.Count = 3
        else
            Hatch.Count = 1
        end
    end,
})

HatchTab:CreateToggle({
    Name = "Skip Animation",
    Icon = "fast-forward",
    IconColor = Aozora.Colors.yellow,
    Desc = L("演出を飛ばす"),
    CurrentValue = false,
    Flag = "SkipEggAnimation",
    Callback = function(v)
        Hatch.SkipAnim = v
        if v then
            if Mod.HatchRenderer and Mod.HatchRenderer.Cancel then
                isolated(Mod.HatchRenderer.Cancel, Mod.HatchRenderer)
            end
            if Mod.SecretHatchRenderer and Mod.SecretHatchRenderer.Cancel then
                isolated(Mod.SecretHatchRenderer.Cancel, Mod.SecretHatchRenderer)
            end
        end
    end,
})

HatchTab:CreateToggle({
    Name = "Stop on Secret",
    Icon = "shield-check",
    IconColor = Aozora.Colors.purple,
    Desc = L("シークレットが出たら Auto Hatch を止める"),
    CurrentValue = true,
    Flag = "HatchStopOnSecret",
    Callback = function(v)
        hatchTracker.stopOnSecret = v
    end,
})

-- ---- 画面の通知 ----------------------------------------------------------
HatchTab:CreateSection({ Name = "In-game Alerts", Icon = "bell" })

HatchTab:CreateToggle({
    Name = "Hatch Alerts",
    Icon = "bell",
    IconColor = Aozora.Colors.yellow,
    Desc = L("いいペットが出たら通知"),
    CurrentValue = true,
    Flag = "HatchNotifyOnRare",
    Callback = function(v)
        hatchTracker.notifyOnRare = v
    end,
})

HatchTab:CreateSegment({
    Name = "Which Pets",
    Icon = "filter",
    IconColor = Aozora.Colors.blue,
    Desc = L("以上のレア度 / 選んだレア度"),
    Options = { "Min Rarity", "Custom" },
    CurrentOption = "Min Rarity",
    Flag = "HatchAlertMode",
    DependsOn = "HatchNotifyOnRare",
    Callback = function(v)
        hatchTracker.alertMode = v
    end,
})

HatchTab:CreateDropdown({
    Name = "Min Rarity",
    Icon = "award",
    IconColor = Aozora.Colors.orange,
    Options = { "Rare", "Epic", "Legendary", "Mythical", "Godly", "Secret" },
    CurrentOption = "Legendary",
    Flag = "HatchAlertMinRarity",
    DependsOn = { Flag = "HatchAlertMode", Value = "Min Rarity" },
    Callback = function(v)
        if type(v) == "string" then
            hatchTracker.alertMinRarity = v
        end
    end,
})

HatchTab:CreateDropdown({
    Name = "Rarities",
    Icon = "tags",
    IconColor = Aozora.Colors.teal,
    Desc = L("いくつでも選べる"),
    Options = { "Rare", "Epic", "Legendary", "Mythical", "Godly", "Secret" },
    MultipleOptions = true,
    CurrentOption = { "Legendary", "Mythical", "Godly", "Secret" },
    Flag = "HatchAlertCustomRarities",
    DependsOn = { Flag = "HatchAlertMode", Value = "Custom" },
    Callback = function(list)
        if type(list) == "table" then
            local map = {}
            for _, r in ipairs(list) do
                map[r] = true
            end
            hatchTracker.alertCustomRarities = map
        end
    end,
})

HatchTab:CreateToggle({
    Name = "Golden & Shiny",
    Icon = "star",
    IconColor = Aozora.Colors.yellow,
    Desc = L("Golden / Shiny も通知"),
    CurrentValue = true,
    Flag = "HatchAlertSpecial",
    DependsOn = "HatchNotifyOnRare",
    Callback = function(v)
        hatchTracker.alertSpecial = v
    end,
})

-- ---- トラッカー (折りたたみ) -----------------------------------------------
local trackerFold = HatchTab:CreateSection({ Name = "Tracker", Collapsible = true, Open = false })

trackerFold:CreateToggle({
    Name = "Show Tracker",
    Icon = "eye",
    IconColor = Aozora.Colors.indigo,
    Desc = L("ヘッダーをドラッグで移動"),
    CurrentValue = true,
    Flag = "HatchTrackerVisible",
    Callback = function(v)
        if HatchHUD then HatchHUD:SetVisible(v) end
    end,
})

trackerFold:CreateSlider({
    Name = "Tracker Size",
    Icon = "maximize-2",
    IconColor = Aozora.Colors.teal,
    Range = { 0.8, 1.3 },
    Increment = 0.05,
    Suffix = "x",
    CurrentValue = 1,
    Flag = "HatchTrackerScale",
    Callback = function(v)
        if HatchHUD then HatchHUD:SetScale(v) end
    end,
})

trackerFold:CreateButton({
    Name = "Reset Position",
    Icon = "move",
    IconColor = Aozora.Colors.gray,
    Desc = L("位置を元に戻す"),
    Callback = function()
        if HatchHUD then
            HatchHUD:ResetPosition()
            Aozora:SetFlag("HatchTrackerVisible", true)
        end
    end,
})

trackerFold:CreateButton({
    Name = "Reset Stats",
    Icon = "rotate-ccw",
    IconColor = Aozora.Colors.red,
    Style = "Danger",
    Desc = L("このセッションのハッチ記録を消す"),
    Callback = function()
        Window:Confirm({
            Title = "reset tracker?",
            Content = L("このセッションのハッチ記録をすべて消します"),
            ConfirmText = "Reset",
            CancelText = "Cancel",
            Danger = true,
            Callback = function()
                resetHatchTracker()
                notify({ Title = "Tracker Reset", Content = "Hatch tracker statistics reset!", Type = "Info", Duration = 2.0 })
            end,
        })
    end,
})
end)

-- ========================================================================
-- Pets: 一番強いペットを装備 / ゴールデンを作る
-- ========================================================================
run(function()
local PetsTab = Window:CreateTab({ Name = "Pets", Desc = "equip best", Icon = "paw-print" })

local function readyCounts()
    local speciesMap = getOwnedNormalPets()
    local req = Golden.PerCraft or 6
    local readySpecies, readyGolden = 0, 0
    for _, info in pairs(speciesMap) do
        local possible = math.floor((info.Count - (Golden.KeepOne and 1 or 0)) / req)
        if possible > 0 then
            readySpecies = readySpecies + 1
            readyGolden = readyGolden + possible
        end
    end
    return readyGolden, readySpecies, speciesMap, req
end

PetsTab:CreateLabel({
    Text = "...",
    Update = function()
        local readyGolden, readySpecies = readyCounts()
        return string.format("equip %s  ·  golden %s  ·  %d golden ready (%d species)  ·  crafted %d",
            PetEquip.Enabled and ("● " .. tostring(PetEquip.Mode)) or "○",
            Golden.Enabled and "●" or "○", readyGolden, readySpecies, Golden.Crafted)
    end,
    UpdateRate = 0.5,
})

-- ---- Equip Best --------------------------------------------------------
PetsTab:CreateSection({ Name = "Equip Best", Icon = "shield-plus" })

PetEquip.Toggle = PetsTab:CreateToggle({
    Name = "Auto Equip Best",
    Icon = "shield-plus",
    IconColor = Aozora.Colors.green,
    Desc = L("一番強いペットを装備する"),
    CurrentValue = false,
    Flag = "AutoEquipBestEnabled",
    Callback = function(v)
        PetEquip.Enabled = v
        if v and PetEquip.EquipNow then
            task.spawn(PetEquip.EquipNow)
        end
    end,
})

PetsTab:CreateSegment({
    Name = "Best For",
    Icon = "sliders-horizontal",
    IconColor = Aozora.Colors.blue,
    Desc = L("何を基準に選ぶか"),
    Options = { "Clicks", "Gems", "Luck" },
    CurrentOption = "Clicks",
    Flag = "EquipBestMode",
    Callback = function(v)
        PetEquip.Mode = v
        if PetEquip.Enabled and PetEquip.EquipNow then
            task.spawn(PetEquip.EquipNow)
        end
    end,
})

PetsTab:CreateButton({
    Name = "Equip Best Now",
    Icon = "check-check",
    IconColor = Aozora.Colors.green,
    Callback = function()
        local ok = PetEquip.EquipNow and PetEquip.EquipNow()
        notify({
            Title = "Equip Best",
            Content = ok and string.format("Equipped best pets (%s)", tostring(PetEquip.Mode)) or "Remote not available",
            Type = ok and "Success" or "Error",
            Duration = 2.5,
        })
    end,
})

local equipMore = PetsTab:CreateCollapsible({ Name = "equip options", Open = false })
equipMore:CreateCheckbox({
    Name = "After Hatching", Icon = "egg", IconColor = Aozora.Colors.teal, CurrentValue = true, Flag = "EquipBestOnHatch",
    Callback = function(v) PetEquip.OnHatch = v end,
})
equipMore:CreateCheckbox({
    Name = "After Golden Craft", Icon = "crown", IconColor = Aozora.Colors.yellow, CurrentValue = true, Flag = "EquipBestOnGolden",
    Callback = function(v) PetEquip.OnGolden = v end,
})
equipMore:CreateSlider({
    Name = "Re-check Every", Icon = "timer", IconColor = Aozora.Colors.gray,
    Range = { 2, 60 }, Increment = 1, Suffix = "s", CurrentValue = 10, Flag = "EquipBestInterval",
    Callback = function(v) PetEquip.Interval = v end,
})
equipMore:CreateButton({
    Name = "Unequip All", Icon = "trash-2", IconColor = Aozora.Colors.gray,
    Callback = function()
        local ok = PetEquip.UnequipAll and PetEquip.UnequipAll()
        notify({ Title = "Pets", Content = ok and "Unequipped all pets" or "Remote not available", Type = ok and "Info" or "Error", Duration = 2 })
    end,
})

-- ---- Expedition ----------------------------------------------------------
PetsTab:CreateSection({ Name = "Expedition", Icon = "sailboat" })
local X = Extra.Expedition
local expCard = PetsTab:CreateParagraph({ Title = "○ off", Content = L("ペットを探検に送ります。") })
live(1, function()
    local data = getPlayerData()
    local mapId, slot, map = X.MapInfo()
    local runs = data and type(data.Expeditions) == "table" and type(data.Expeditions.Runs) == "table" and data.Expeditions.Runs or {}
    local cur = runs[slot]
    local line
    if type(cur) == "table" then
        local left = (tonumber(cur.ReadyAt) or 0) - Workspace:GetServerTimeNow()
        local isl = Mod.ExpeditionFormula and Mod.ExpeditionFormula.FindIsland and isolated(Mod.ExpeditionFormula.FindIsland, cur.MapId or mapId, cur.IslandId)
        line = string.format("⛵ %s  ·  %s", isl and isl.Name or tostring(cur.IslandId), left > 0 and (L("あと ") .. Machines.Clock(left)) or L("帰ってきました"))
    else
        line = L("⛵ 出かけていません")
    end
    local done, total = 0, 0
    for _, isl in ipairs(map and map.Islands or {}) do
        total = total + 1
        if X.IslandState(data, mapId, isl) == "Done" then done = done + 1 end
    end
    local title = X.Enabled and ("● " .. tostring(X.Status)) or "○ off"
    local content = string.format(L("%s\n島 %d/%d クリア  ·  送った %d  ·  受け取った %d%s"), line, done, total, X.Sent, X.Collected,
        X.Last and (L("  ·  最後: ") .. X.Last) or "")
    return function() expCard:Set({ Title = title, Content = content }) end
end)
PetsTab:CreateToggle({
    Name = "Auto Expedition", Icon = "sailboat", IconColor = Aozora.Colors.teal, CurrentValue = false, Flag = "AutoExpedition",
    Desc = L("受け取って次に送る"),
    Callback = function(v) X.Enabled = v if v then X.Status = L("準備中") end end,
})
local ISLAND_NAMES, ISLAND_ID = {}, {}
run(function()
    local _, _, map = X.MapInfo()
    for _, isl in ipairs(map and map.Islands or {}) do
        local label = string.format("%s (%s)", tostring(isl.Name), tostring(isl.Duration or (tostring(isl.Hours) .. "h")))
        table.insert(ISLAND_NAMES, label)
        ISLAND_ID[label] = isl.Id
    end
    if #ISLAND_NAMES == 0 then ISLAND_NAMES = { L("(ExpeditionMapConfig を読めません)") } end
end)
PetsTab:CreateSegment({
    Name = "Island", Icon = "map", IconColor = Aozora.Colors.gray, Options = { "Next Island", "Selected" }, CurrentOption = "Next Island",
    Flag = "ExpeditionIslandMode", Desc = L("Next: 未クリアの島から順に"),
    Callback = function(v) if type(v) == "string" then X.IslandMode = v end end,
})
PetsTab:CreateDropdown({
    Name = "Selected Island", Icon = "map-pin", IconColor = Aozora.Colors.blue, Options = ISLAND_NAMES, Flag = "ExpeditionIsland",
    DependsOn = { Flag = "ExpeditionIslandMode", Value = "Selected" },
    Callback = function(v) if type(v) == "string" and ISLAND_ID[v] then X.Selected = ISLAND_ID[v] end end,
})
PetsTab:CreateSegment({
    Name = "Crew", Icon = "users", IconColor = Aozora.Colors.gray, Options = { "Best Bonus", "Level Up" }, CurrentOption = "Best Bonus",
    Flag = "ExpeditionCrewMode", Desc = L("Best Bonus: レア度順 / Level Up: 育成"),
    Callback = function(v) if type(v) == "string" then X.CrewMode = v end end,
})
local xMore = PetsTab:CreateCollapsible({ Name = "expedition options", Open = false })
xMore:CreateStepper({ Name = "Crew Size", Icon = "users", IconColor = Aozora.Colors.orange, Min = 1, Max = 5, Step = 1, CurrentValue = 5,
    Flag = "ExpeditionCrewSize", Callback = function(v) X.CrewSize = math.clamp(math.floor(tonumber(v) or 5), 1, 5) end })
xMore:CreateCheckbox({ Name = "Auto Send", Icon = "send", IconColor = Aozora.Colors.green, CurrentValue = true, Flag = "ExpeditionAutoSend",
    Callback = function(v) X.AutoSend = v end })
xMore:CreateCheckbox({ Name = "Auto Collect", Icon = "gift", IconColor = Aozora.Colors.yellow, CurrentValue = true, Flag = "ExpeditionAutoCollect",
    Callback = function(v) X.AutoCollect = v end })
xMore:CreateCheckbox({ Name = "Use Equipped Pets Too", Icon = "user-check", IconColor = Aozora.Colors.gray, CurrentValue = false, Flag = "ExpeditionUseEquipped",
    Callback = function(v) X.UseEquipped = v end })
xMore:CreateCheckbox({ Name = "Go to Pad", Icon = "map-pin", IconColor = Aozora.Colors.blue, CurrentValue = true, Flag = "ExpeditionGoTo",
    Callback = function(v) X.GoToPad = v end })
xMore:CreateCheckbox({ Name = "Come Back After", Icon = "undo-2", IconColor = Aozora.Colors.teal, CurrentValue = true, Flag = "ExpeditionReturn",
    Callback = function(v) X.ReturnAfter = v end })
xMore:CreateButton({ Name = "Go to Expedition Pad", Icon = "map-pin", IconColor = Aozora.Colors.blue,
    Desc = L("パッドを探して移動する"),
    Callback = function()
        task.spawn(function()
            local ok, err = Machines.Visit("ExpeditionsPad", function() return true end, false)
            notify({ Title = "Expedition", Content = ok and L("パッドに着きました") or tostring(err or L("見つかりませんでした")),
                Type = ok and "Success" or "Error", Duration = 3 })
        end)
    end })

task.defer(function()
    task.wait(0.15)
    updateGallery3DIcons()
end)
end)

-- ========================================================================
-- Dig: Autumn 島の Digsite の穴掘りミニゲームを自動で回す
-- ========================================================================
run(function()
local DigTab = Minigame.Panel("Dig", "⛏️ Dig  ·  Autumn Digsite")

local HOW_TO = L("Autumn の Digsite を自動で掘ります (1 時間 10 回)。\n")
    .. L("使い切ったらリセットまで待ちます。")

local statusCard = DigTab:CreateParagraph({ Title = "○ off", Content = HOW_TO })

local digsBar = DigTab:CreateProgress({
    Name = "Digs Left",
    Icon = "shovel",
    IconColor = Aozora.Colors.orange,
    CurrentValue = 1,
    Color = Aozora.Colors.orange,
    Format = function(v) return string.format("%d / 10", math.floor(v * 10 + 0.5)) end,
})

local function clockText(sec)
    sec = math.max(0, math.floor(tonumber(sec) or 0))
    return string.format("%02d:%02d", math.floor(sec / 60), sec % 60)
end

live(0.5, function()
    -- (GetAllowance は 2 つの値を返すので、and / or で挟まずにそのまま受け取る)
    local left, cooldown = 10, 0
    if Dig.GetAllowance then
        left, cooldown = Dig.GetAllowance()
    end
    left, cooldown = tonumber(left) or 10, tonumber(cooldown) or 0
    local here = Dig.IsAtSite and Dig.IsAtSite() or false

    local items = {}
    for name, n in pairs(Dig.Items) do
        table.insert(items, string.format("%s ×%d", name, n))
    end
    table.sort(items)

    local title, content
    if not Dig.Enabled then
        title = string.format("○ off  ·  %d / 10 digs left", left)
        content = HOW_TO
    else
        title = "● " .. tostring(Dig.Status or "working")
        local reset = left <= 0 and (L("次のリセットまで ") .. clockText(cooldown)) or L("今すぐ掘れる")
        content = string.format(L("場所: %s  ·  %s\nこのセッションで %d 回成功%s"),
            here and L("Digsite にいる") or L("Digsite の外"), reset, Dig.TotalWon,
            #items > 0 and ("  ·  " .. table.concat(items, ", ")) or "")
    end
    return function()
        statusCard:Set({ Title = title, Content = content })
        digsBar:Set(math.clamp(left / 10, 0, 1), true)
    end
end)

-- ---- メイン --------------------------------------------------------------
DigTab:CreateSection({ Name = "Auto Dig", Icon = "shovel" })

Dig.Toggle = DigTab:CreateToggle({
    Name = "Auto Dig",
    Icon = "shovel",
    IconColor = Aozora.Colors.orange,
    CurrentValue = false,
    Flag = "AutoDigEnabled",
    Callback = function(v)
        Dig.Enabled = v
        if v and Dig.AutoTeleport and Dig.Teleport then
            task.spawn(function()
                if Dig.IsAtSite and not Dig.IsAtSite() then
                    local hrp = getHRP()
                    if hrp and not Dig.SavedCFrame then Dig.SavedCFrame = hrp.CFrame end
                    Dig.Teleport()
                end
            end)
        end
    end,
})

DigTab:CreateToggle({
    Name = "Go to Digsite",
    Icon = "map-pin",
    IconColor = Aozora.Colors.blue,
    Desc = L("掘れる時に Digsite へ行く"),
    CurrentValue = true,
    Flag = "AutoTeleportDigsite",
    Callback = function(v)
        Dig.AutoTeleport = v
    end,
})

DigTab:CreateToggle({
    Name = "Come Back When Done",
    Icon = "undo-2",
    IconColor = Aozora.Colors.teal,
    Desc = L("終わったら元の場所へ戻る"),
    CurrentValue = false,
    Flag = "AutoReturnAfterDigs",
    Callback = function(v)
        Dig.AutoReturn = v
    end,
})

-- ---- その場で使うボタン ------------------------------------------------------
DigTab:CreateSection({ Name = "Actions", Icon = "mouse-pointer-click" })

DigTab:CreateButton({
    Name = "Teleport to Digsite",
    Icon = "map-pin",
    IconColor = Aozora.Colors.blue,
    Callback = function()
        task.spawn(function()
            local hrp = getHRP()
            if hrp and not Dig.SavedCFrame then Dig.SavedCFrame = hrp.CFrame end
            local ok = Dig.Teleport and Dig.Teleport()
            notify({
                Title = "Digsite",
                Content = ok and L("Digsite へ移動しました") or L("Digsite が見つかりません"),
                Type = ok and "Success" or "Error",
                Duration = 2.5,
            })
        end)
    end,
})

DigTab:CreateButton({
    Name = "Go Back",
    Icon = "undo-2",
    IconColor = Aozora.Colors.teal,
    Desc = L("元の場所へ戻る"),
    Callback = function()
        local hrp = getHRP()
        if hrp and Dig.SavedCFrame then
            hrp.CFrame = Dig.SavedCFrame
            Dig.SavedCFrame = nil
            notify({ Title = "Digsite", Content = L("元の場所へ戻りました"), Type = "Success", Duration = 2 })
        else
            notify({ Title = "Digsite", Content = L("戻る場所が保存されていません"), Type = "Warning", Duration = 2 })
        end
    end,
})

-- ---- 細かい設定 (普段は閉じておく) -------------------------------------------
local more = DigTab:CreateCollapsible({ Name = "advanced", Open = false })

more:CreateToggle({
    Name = "Perfect Hits",
    Icon = "crosshair",
    IconColor = Aozora.Colors.yellow,
    Desc = L("真ん中を狙う"),
    CurrentValue = true,
    Flag = "PerfectHitsOnly",
    Callback = function(v)
        Dig.PerfectHits = v
    end,
})

more:CreateToggle({
    Name = "Close Reward Popup",
    Icon = "x-circle",
    IconColor = Aozora.Colors.gray,
    Desc = L("掘れた時のポップアップを自動で閉じる"),
    CurrentValue = true,
    Flag = "AutoCloseDigPopup",
    Callback = function(v)
        Dig.AutoClosePopup = v
    end,
})

more:CreateSlider({
    Name = "Round Delay",
    Icon = "timer",
    IconColor = Aozora.Colors.gray,
    Desc = L("1 ラウンドごとの待ち時間"),
    Range = { 0.16, 0.5 },
    Increment = 0.02,
    Suffix = "s",
    CurrentValue = 0.2,
    Flag = "DigHitDelay",
    Callback = function(v)
        Dig.Delay = v
    end,
})

more:CreateButton({
    Name = "Cancel Current Dig",
    Icon = "x",
    IconColor = Aozora.Colors.red,
    Desc = L("止まった時に使う"),
    Callback = function()
        task.spawn(function()
            if Dig.CancelRemote then
                isolated(Dig.CancelRemote.InvokeServer, Dig.CancelRemote)
            end
            notify({ Title = "Digsite", Content = L("掘るのをキャンセルしました"), Type = "Info", Duration = 2 })
        end)
    end,
})

more:CreateButton({
    Name = "Reset Stats",
    Icon = "rotate-ccw",
    IconColor = Aozora.Colors.gray,
    Callback = function()
        Dig.TotalWon = 0
        Dig.Items = {}
    end,
})
end)

-- ========================================================================
-- Craft: Auto Diamond / Auto Rainbow / Auto Honey Pot
--   上の切り替えで 1 つずつ表示 (全部並べると長くて見づらいので)
-- ========================================================================
run(function()
local CraftTab = Window:CreateTab({ Name = "Craft", Desc = "golden · diamond · rainbow · honey", Icon = "flask-conical" })
local D, R, H = Machines.Diamond, Machines.Rainbow, Honey
Golden.ExtraGalleries = Golden.ExtraGalleries or {}

local function clock(sec)
    sec = math.max(0, math.floor(sec or 0))
    if sec >= 3600 then return string.format("%d:%02d:%02d", math.floor(sec / 3600), math.floor(sec % 3600 / 60), sec % 60) end
    return string.format("%d:%02d", math.floor(sec / 60), sec % 60)
end

-- ギャラリーのタイル (Golden と同じ形: 写真 + 名前 + 持っている数)
local function petItems(tier, per, opt)
    local items = {}
    for name, g in pairs(Machines.Groups(tier, opt.KeepEquipped, opt.ProtectSecrets)) do
        local count = #g.Ids
        local possible = math.max(0, math.floor((count - (opt.KeepOne and 1 or 0)) / math.max(1, per)))
        local img = getPetImage(name)
        table.insert(items, {
            Id = name, Name = name, Pet = name, Tier = tier, Possible = possible, Count = count, Pixelated = false,
            Desc = string.format("x%d · %d ready", count, possible),
            Tag = possible > 0 and Aozora.Colors.green or nil,
            Image = (img and img ~= "" and not string.find(img, "102331087345952")) and img or "",
        })
    end
    table.sort(items, function(a, b)
        if a.Possible ~= b.Possible then return a.Possible > b.Possible end
        if a.Count ~= b.Count then return a.Count > b.Count end
        return a.Name < b.Name
    end)
    if #items == 0 then
        table.insert(items, { Id = "None", Name = "No " .. tier .. " Pets", Desc = L("まだありません"), Image = "", Pixelated = false })
    end
    return items
end

local function signature(items)
    local parts = {}
    for _, it in ipairs(items) do table.insert(parts, tostring(it.Id) .. ":" .. tostring(it.Count) .. ":" .. tostring(it.Possible)) end
    return table.concat(parts, ";")
end

-- ---- 状態 (1 枚にまとめる) --------------------------------------------------
local statusCard = CraftTab:CreateParagraph({ Title = "○ off", Content = L("マシンを自動で使います。") })
live(1, function()
    local on = {}
    if Golden.Enabled then table.insert(on, "Golden") end
    if D.Enabled then table.insert(on, "Diamond") end
    if R.Enabled then table.insert(on, "Rainbow") end
    if H.Enabled then table.insert(on, "Honey") end
    if Extra.Fusion.Enabled then table.insert(on, "Fusion") end
    local now = Workspace:GetServerTimeNow()
    local pods = {}
    for _, entry in pairs(Machines.RainbowQueue()) do
        if type(entry) == "table" then
            local left = (tonumber(entry.EndTime) or now) - now
            table.insert(pods, string.format("%s %s", tostring(entry.Name), left <= 0 and "✓" or clock(left)))
        end
    end
    local pots = {}
    local okS, data, ready, empty, busy = pcall(Honey.State)
    if okS and data then
        if #ready > 0 then table.insert(pots, string.format("✓ %d", #ready)) end
        for _, b in ipairs(busy or {}) do
            table.insert(pots, string.format("%s %s", tostring(b.Entry.Output and b.Entry.Output.Key or "?"), clock(b.ReadyAt - now)))
        end
        if #empty > 0 then table.insert(pots, string.format(L("空き %d"), #empty)) end
    end
    local title = #on > 0 and ("● " .. table.concat(on, " · ")) or "○ off"
    -- Golden: 今作れる数 (同じペット / 1 回に使う数)
    local req = Golden.PerCraft or 6
    local gReady, gSpecies, gBest, gBestCount = 0, 0, nil, 0
    for name, info in pairs(getOwnedNormalPets()) do
        local avail = info.Count - (Golden.KeepOne and 1 or 0)
        local n = math.floor(avail / req)
        if n > 0 then gReady = gReady + n gSpecies = gSpecies + 1 end
        if info.Count > gBestCount then gBest, gBestCount = name, info.Count end
    end
    local gText
    if Golden.TargetMode ~= "All Pets" then
        local info = Golden.SelectedPet and getOwnedNormalPets()[Golden.SelectedPet]
        gText = Golden.SelectedPet and string.format(L("%s %d/%d 体"), Golden.SelectedPet, info and info.Count or 0, req) or L("ペットを選んでください")
    elseif gReady > 0 then
        gText = string.format(L("%d 体作れる (%d 種類)"), gReady, gSpecies)
    else
        gText = gBest and string.format(L("作れません (一番多い %s が %d/%d 体)"), gBest, gBestCount, req) or L("普通のペットがいません")
    end
    local content = table.concat({
        string.format(L("👑 %s  ·  作った %d"), gText, Golden.Crafted or 0),
        string.format(L("💎 %s  ·  成功 %d"), tostring(D.Status), Machines.DiamondMade),
        string.format(L("🌈 %s  ·  受け取り %d  ·  %s"), tostring(R.Status), Machines.RainbowMade, #pods > 0 and table.concat(pods, ", ") or L("ポッド空き")),
        string.format("🍯 %s  ·  %s", tostring(H.Status), #pots > 0 and table.concat(pots, ", ") or "-"),
        string.format(L("🧬 %s  ·  受け取り %d%s"), tostring(Extra.Fusion.Status), Extra.Fusion.Claimed, Extra.Fusion.Last and (L("  ·  最後: ") .. Extra.Fusion.Last) or ""),
    }, "\n")
    return function() statusCard:Set({ Title = title, Content = content }) end
end)

-- ---- 切り替え ----------------------------------------------------------------
local panels = {}
local currentPanel = "Golden"
CraftTab:CreateSegment({
    Name = "Machine", Icon = "layout-grid", IconColor = Aozora.Colors.blue,
    Options = { "Golden", "Diamond", "Rainbow", "Fusion", "Honey Pot" }, CurrentOption = "Golden", Flag = "CraftPanel3",
    Callback = function(v)
        if type(v) == "string" then currentPanel = v end
        for name, fold in pairs(panels) do
            pcall(function() fold:SetVisible(name == currentPanel) end)
        end
        task.delay(0.1, updateGallery3DIcons)
    end,
})

-- ==== Golden ==================================================================
local gp = CraftTab:CreateCollapsible({ Name = "👑 Golden  ·  Normal → Golden", Open = true })
panels["Golden"] = gp
Golden.Toggle = gp:CreateToggle({
    Name = "Auto Golden", Icon = "crown", IconColor = Aozora.Colors.yellow, CurrentValue = false, Flag = "AutoGoldenEnabled",
    Desc = L("同じペットで Golden を作る"),
    Callback = function(v)
        Golden.Enabled = v
        if v then Golden.Crafted = 0 end
    end,
})
gp:CreateSegment({
    Name = "Which Pets", Icon = "sliders-horizontal", IconColor = Aozora.Colors.gray, Options = { "All Pets", "Selected" },
    CurrentOption = "All Pets", Flag = "GoldenWhichPets", Desc = L("All: 全部 / Selected: 選んだペット"),
    Callback = function(v) if type(v) == "string" then Golden.TargetMode = v end end,
})
Golden.Gallery = gp:CreateGallery({
    Name = "Normal Pets → Golden", Search = true, AllowNone = true, Flag = "SelectedGoldenPetGallery",
    Items = buildGalleryItems(getOwnedNormalPets()),
    DependsOn = { Flag = "GoldenWhichPets", Value = "Selected" },
    Callback = function(id)
        Golden.SelectedPet = (id and id ~= "None") and id or nil
        Golden.Crafted = 0
    end,
})
gp:CreateStepper({
    Name = "Pets per Craft", Icon = "users", IconColor = Aozora.Colors.orange, Min = 1, Max = 6, Step = 1, CurrentValue = 6,
    Flag = "GoldenPetsPerCraft", Desc = L("6 体で 100%。少ないと失敗して無くなる"),
    Callback = function(v) Golden.PerCraft = math.clamp(math.floor(tonumber(v) or 6), 1, 6) end,
})
local gMore = gp:CreateCollapsible({ Name = "options", Open = false })
gMore:CreateCheckbox({ Name = "Keep 1 of Each", Icon = "bookmark", IconColor = Aozora.Colors.green, CurrentValue = false, Flag = "KeepOneNormalPet",
    Callback = function(v) Golden.KeepOne = v end })
gMore:CreateCheckbox({ Name = "Use Equipped Pets Too", Icon = "user-check", IconColor = Aozora.Colors.gray, CurrentValue = false, Flag = "GoldenUseEquipped",
    Callback = function(v) Golden.UseEquipped = v end })
gMore:CreateCheckbox({ Name = "Protect Secrets", Icon = "shield-alert", IconColor = Aozora.Colors.red, CurrentValue = true, Flag = "ProtectSecretPets",
    Callback = function(v) Golden.ProtectSecrets = v end })
gMore:CreateCheckbox({ Name = "Go to Machine", Icon = "map-pin", IconColor = Aozora.Colors.blue, CurrentValue = true, Flag = "GoldenGoTo",
    Callback = function(v) Golden.GoToMachine = v end })
gMore:CreateCheckbox({ Name = "Come Back After", Icon = "undo-2", IconColor = Aozora.Colors.teal, CurrentValue = true, Flag = "GoldenReturn",
    Callback = function(v) Golden.ReturnAfter = v end })
gMore:CreateSlider({ Name = "Craft Delay", Icon = "timer", IconColor = Aozora.Colors.gray, Range = { 0.1, 3 }, Increment = 0.05, Suffix = "s",
    CurrentValue = 0.25, Flag = "GoldenCraftDelay", Callback = function(v) Golden.Delay = tonumber(v) or 0.25 end })
gMore:CreateSlider({ Name = "Stop After", Icon = "hash", IconColor = Aozora.Colors.teal, Desc = L("この数で止める (0 = 止めない)"),
    Range = { 0, 100 }, Increment = 1, Suffix = "", CurrentValue = 0, Flag = "GoldenStopAfter",
    Callback = function(v)
        local n = math.floor(tonumber(v) or 0)
        Golden.TargetCount = math.max(1, n)
        Golden.LimitMode = n > 0 and "Custom Count" or "No Limit"
    end })
gMore:CreateButton({ Name = "Craft All Now", Icon = "zap", IconColor = Aozora.Colors.green, Desc = L("今作れる分を全部作る"),
    Callback = function()
        task.spawn(function()
            local total, species = craftAllEligiblePets()
            if total > 0 then
                notify({ Title = "Golden", Content = string.format(L("%d 体作りました (%d 種類)"), total, species), Type = "Success", Duration = 3 })
            else
                notify({ Title = "Golden", Content = string.format(L("同じペットが %d 体いりません"), Golden.PerCraft or 6), Type = "Warning", Duration = 2.5 })
            end
        end)
    end })
gMore:CreateButton({ Name = "Go to Golden Machine", Icon = "map-pin", IconColor = Aozora.Colors.blue,
    Callback = function()
        task.spawn(function()
            if not teleportToGoldenMachine() then
                notify({ Title = "Golden Machine", Content = L("Golden Machine が見つかりません"), Type = "Error", Duration = 2.5 })
            end
        end)
    end })

-- ==== Diamond =================================================================
local dp = CraftTab:CreateCollapsible({ Name = "💎 Diamond  ·  Golden → Diamond", Open = true })
panels["Diamond"] = dp
dp:CreateToggle({
    Name = "Auto Diamond", Icon = "gem", IconColor = Aozora.Colors.blue, CurrentValue = false, Flag = "AutoDiamond",
    Desc = L("同じ Golden で Diamond を作る"),
    Callback = function(v) D.Enabled = v D.RetryAt = 0 if v then D.Status = L("準備中") D.MadeAtStart = Machines.DiamondMade end end,
})
dp:CreateSegment({
    Name = "Which Pets", Icon = "sliders-horizontal", IconColor = Aozora.Colors.gray, Options = { "All Pets", "Selected" },
    CurrentOption = "All Pets", Flag = "DiamondMode", Desc = L("All: 全部 / Selected: 選んだペット"),
    Callback = function(v) if type(v) == "string" then D.Mode = v end end,
})
local dGallery = dp:CreateGallery({
    Name = "Golden Pets → Diamond", Search = true, AllowNone = true, Flag = "DiamondPetGallery",
    Items = petItems("Golden", D.PerCraft, D),
    DependsOn = { Flag = "DiamondMode", Value = "Selected" },
    Callback = function(id) D.Selected = (id and id ~= "None") and id or nil end,
})
table.insert(Golden.ExtraGalleries, { Title = "Golden Pets → Diamond", Gallery = dGallery })
dp:CreateStepper({
    Name = "Pets per Craft", Icon = "users", IconColor = Aozora.Colors.orange, Min = 1, Max = 5, Step = 1, CurrentValue = 5,
    Flag = "DiamondPerCraft", Desc = L("5 体で 100%。少ないと失敗して無くなる"),
    Callback = function(v) D.PerCraft = math.clamp(math.floor(tonumber(v) or 5), 1, 5) end,
})
local dMore = dp:CreateCollapsible({ Name = "options", Open = false })
dMore:CreateCheckbox({ Name = "Keep 1 of Each", Icon = "bookmark", IconColor = Aozora.Colors.green, CurrentValue = false, Flag = "DiamondKeepOne2",
    Callback = function(v) D.KeepOne = v end })
dMore:CreateCheckbox({ Name = "Use Equipped Pets Too", Icon = "user-check", IconColor = Aozora.Colors.gray, CurrentValue = true, Flag = "DiamondUseEquipped",
    Callback = function(v) D.KeepEquipped = not v end })
dMore:CreateCheckbox({ Name = "Protect Secrets", Icon = "shield-alert", IconColor = Aozora.Colors.red, CurrentValue = true, Flag = "DiamondProtectSecrets",
    Callback = function(v) D.ProtectSecrets = v end })
dMore:CreateCheckbox({ Name = "Go to Machine", Icon = "map-pin", IconColor = Aozora.Colors.blue, CurrentValue = true, Flag = "DiamondGoTo",
    Callback = function(v) D.GoToMachine = v end })
dMore:CreateCheckbox({ Name = "Come Back After", Icon = "undo-2", IconColor = Aozora.Colors.teal, CurrentValue = true, Flag = "DiamondReturn",
    Callback = function(v) D.ReturnAfter = v end })
dMore:CreateSlider({ Name = "Craft Delay", Icon = "timer", IconColor = Aozora.Colors.gray, Range = { 0.1, 3 }, Increment = 0.05, Suffix = "s",
    CurrentValue = 0.4, Flag = "DiamondDelay", Callback = function(v) D.Delay = tonumber(v) or 0.4 end })
dMore:CreateSlider({ Name = "Stop After", Icon = "hash", IconColor = Aozora.Colors.teal, Desc = L("この数で止める (0 = 止めない)"),
    Range = { 0, 100 }, Increment = 1, Suffix = "", CurrentValue = 0, Flag = "DiamondStopAfter",
    Callback = function(v)
        local n = math.floor(tonumber(v) or 0)
        D.TargetCount = math.max(1, n)
        D.LimitMode = n > 0 and "Custom Count" or "No Limit"
    end })
dMore:CreateButton({ Name = "Go to Diamond Machine", Icon = "map-pin", IconColor = Aozora.Colors.blue,
    Callback = function()
        task.spawn(function()
            local ok, err = Machines.Visit("Diamond", function() return true end, false)
            if not ok then notify({ Title = "Diamond Machine", Content = tostring(err or L("移動できませんでした")), Type = "Error", Duration = 3 }) end
        end)
    end })

-- ==== Rainbow =================================================================
local rp = CraftTab:CreateCollapsible({ Name = "🌈 Rainbow  ·  Diamond → Rainbow", Open = true })
panels["Rainbow"] = rp
rp:CreateToggle({
    Name = "Auto Rainbow", Icon = "rainbow", IconColor = Aozora.Colors.pink, CurrentValue = false, Flag = "AutoRainbow",
    Desc = L("同じ Diamond で Rainbow を作る"),
    Callback = function(v) R.Enabled = v R.RetryAt = 0 if v then R.Status = L("準備中") R.MadeAtStart = Machines.RainbowMade end end,
})
rp:CreateSegment({
    Name = "Which Pets", Icon = "sliders-horizontal", IconColor = Aozora.Colors.gray, Options = { "All Pets", "Selected" },
    CurrentOption = "All Pets", Flag = "RainbowMode",
    Callback = function(v) if type(v) == "string" then R.Mode = v end end,
})
local rGallery = rp:CreateGallery({
    Name = "Diamond Pets → Rainbow", Search = true, AllowNone = true, Flag = "RainbowPetGallery",
    Items = petItems("Diamond", R.PerFuse, R),
    DependsOn = { Flag = "RainbowMode", Value = "Selected" },
    Callback = function(id) R.Selected = (id and id ~= "None") and id or nil end,
})
table.insert(Golden.ExtraGalleries, { Title = "Diamond Pets → Rainbow", Gallery = rGallery })
rp:CreateStepper({
    Name = "Pets per Fuse", Icon = "users", IconColor = Aozora.Colors.orange, Min = 2, Max = 5, Step = 1, CurrentValue = 5,
    Flag = "RainbowPerFuse", Desc = L("5 体 30 秒 / 4 体 1 時間 / 3 体 2.5 時間 / 2 体 5 時間"),
    Callback = function(v) R.PerFuse = math.clamp(math.floor(tonumber(v) or 5), 2, 5) end,
})
local rMore = rp:CreateCollapsible({ Name = "options", Open = false })
rMore:CreateCheckbox({ Name = "Keep 1 of Each", Icon = "bookmark", IconColor = Aozora.Colors.green, CurrentValue = false, Flag = "RainbowKeepOne2",
    Callback = function(v) R.KeepOne = v end })
rMore:CreateCheckbox({ Name = "Use Equipped Pets Too", Icon = "user-check", IconColor = Aozora.Colors.gray, CurrentValue = true, Flag = "RainbowUseEquipped",
    Callback = function(v) R.KeepEquipped = not v end })
rMore:CreateCheckbox({ Name = "Protect Secrets", Icon = "shield-alert", IconColor = Aozora.Colors.red, CurrentValue = true, Flag = "RainbowProtectSecrets",
    Callback = function(v) R.ProtectSecrets = v end })
rMore:CreateCheckbox({ Name = "Go to Machine", Icon = "map-pin", IconColor = Aozora.Colors.blue, CurrentValue = true, Flag = "RainbowGoTo",
    Callback = function(v) R.GoToMachine = v end })
rMore:CreateCheckbox({ Name = "Come Back After", Icon = "undo-2", IconColor = Aozora.Colors.teal, CurrentValue = true, Flag = "RainbowReturn",
    Callback = function(v) R.ReturnAfter = v end })
rMore:CreateSlider({ Name = "Check Every", Icon = "timer", IconColor = Aozora.Colors.gray, Range = { 3, 120 }, Increment = 1, Suffix = "s",
    CurrentValue = 10, Flag = "RainbowInterval", Callback = function(v) R.Interval = tonumber(v) or 10 end })
rMore:CreateSlider({ Name = "Stop After", Icon = "hash", IconColor = Aozora.Colors.teal, Desc = L("この数で止める (0 = 止めない)"),
    Range = { 0, 100 }, Increment = 1, Suffix = "", CurrentValue = 0, Flag = "RainbowStopAfter",
    Callback = function(v)
        local n = math.floor(tonumber(v) or 0)
        R.TargetCount = math.max(1, n)
        R.LimitMode = n > 0 and "Custom Count" or "No Limit"
    end })
rMore:CreateCheckbox({ Name = "Auto Claim", Icon = "gift", IconColor = Aozora.Colors.pink, CurrentValue = true, Flag = "RainbowAutoClaim",
    Callback = function(v) R.AutoClaim = v end })
rMore:CreateCheckbox({ Name = "Use Fewer If Needed", Icon = "layers", IconColor = Aozora.Colors.gray, CurrentValue = false, Flag = "RainbowUseWhatIHave",
    Callback = function(v) R.UseWhatIHave = v end })
rMore:CreateButton({ Name = "Go to Rainbow Machine", Icon = "map-pin", IconColor = Aozora.Colors.blue,
    Callback = function()
        task.spawn(function()
            local ok, err = Machines.Visit("Rainbow", function() return true end, false)
            if not ok then notify({ Title = "Rainbow Machine", Content = tostring(err or L("移動できませんでした")), Type = "Error", Duration = 3 }) end
        end)
    end })

-- ==== Honey Pot ===============================================================
local hp = CraftTab:CreateCollapsible({ Name = "🍯 Honey Pot", Open = true })
panels["Honey Pot"] = hp

local RECIPE_NAMES, RECIPE_KEY = {}, {}
run(function()
    local c = Mod.HoneyPotConfig
    for _, r in ipairs(c and c.Recipes or {}) do
        local name = r.Key
        pcall(function() name = c.Describe(r.Output).Name or r.Key end)
        local label = string.format("%s (%ds)", tostring(name), r.Seconds or 0)
        table.insert(RECIPE_NAMES, label)
        RECIPE_KEY[label] = r.Key
    end
    if #RECIPE_NAMES == 0 then RECIPE_NAMES = { L("(HoneyPotConfig を読めません)") } end
end)

hp:CreateToggle({
    Name = "Auto Honey Pot", Icon = "cooking-pot", IconColor = Aozora.Colors.yellow, CurrentValue = false, Flag = "AutoHoneyPot",
    Desc = L("できたら受け取って次を作る"),
    Callback = function(v) H.Enabled = v if v then H.Status = L("準備中") end end,
})
hp:CreateDropdown({
    Name = "Recipes", Icon = "book-open", IconColor = Aozora.Colors.orange, Options = RECIPE_NAMES, MultipleOptions = true,
    CurrentOption = {}, Flag = "HoneyRecipes", Desc = L("材料は Break の Mob から出る"),
    Callback = function(list)
        if type(list) ~= "table" then return end
        local map = {}
        for _, label in ipairs(list) do if RECIPE_KEY[label] then map[RECIPE_KEY[label]] = true end end
        H.Recipes = map
    end,
})
local hMore = hp:CreateCollapsible({ Name = "options", Open = false })
hMore:CreateSegment({ Name = "Order", Icon = "arrow-down-up", IconColor = Aozora.Colors.gray, Options = { "List Order", "Longest First", "Shortest First" },
    CurrentOption = "List Order", Flag = "HoneyPriority", Callback = function(v) if type(v) == "string" then H.Priority = v end end })
hMore:CreateSlider({ Name = "Batch Size", Icon = "package", IconColor = Aozora.Colors.gray, Range = { 1, 100 }, Increment = 1, Suffix = "",
    CurrentValue = 100, Flag = "HoneyAmount", Callback = function(v) H.Amount = tonumber(v) or 100 end })
hMore:CreateCheckbox({ Name = "Auto Claim", Icon = "gift", IconColor = Aozora.Colors.yellow, CurrentValue = true, Flag = "HoneyAutoClaim",
    Callback = function(v) H.AutoClaim = v end })
hMore:CreateCheckbox({ Name = "Auto Craft", Icon = "flame", IconColor = Aozora.Colors.orange, CurrentValue = true, Flag = "HoneyAutoCraft",
    Callback = function(v) H.AutoCraft = v end })
hMore:CreateCheckbox({ Name = "Come Back After", Icon = "undo-2", IconColor = Aozora.Colors.teal, CurrentValue = true, Flag = "HoneyReturn",
    Callback = function(v) H.ReturnAfter = v end })
hMore:CreateSlider({ Name = "Check Every", Icon = "timer", IconColor = Aozora.Colors.gray, Range = { 5, 300 }, Increment = 5, Suffix = "s",
    CurrentValue = 15, Flag = "HoneyInterval", Callback = function(v) H.Interval = tonumber(v) or 15 end })

-- ==== Secret Fusion ===========================================================
local FU = Extra.Fusion
local fp = CraftTab:CreateCollapsible({ Name = "🧬 Fusion  ·  Secrets → Secret", Open = true })
panels["Fusion"] = fp
fp:CreateToggle({
    Name = "Auto Fusion", Icon = "atom", IconColor = Aozora.Colors.red, CurrentValue = false, Flag = "AutoFusion",
    Desc = L("できたら受け取る"),
    Callback = function(v) FU.Enabled = v if v then FU.Status = L("準備中") end end,
})
fp:CreateToggle({
    Name = "Auto Fuse Secrets", Icon = "triangle-alert", IconColor = Aozora.Colors.orange, CurrentValue = false, Flag = "FusionAutoStart",
    Desc = L("⚠ 入れたペットは無くなります。鍵付き・装備中は使いません"),
    Callback = function(v) FU.AutoStart = v end,
})
fp:CreateStepper({
    Name = "Secrets per Fuse", Icon = "users", IconColor = Aozora.Colors.orange, Min = 1, Max = 4, Step = 1, CurrentValue = 4,
    Flag = "FusionInputs", Desc = L("4 体がおすすめ"),
    Callback = function(v) FU.Inputs = math.clamp(math.floor(tonumber(v) or 4), 1, 4) end,
})
local fMore = fp:CreateCollapsible({ Name = "options", Open = false })
fMore:CreateCheckbox({ Name = "Keep 1 of Each", Icon = "bookmark", IconColor = Aozora.Colors.green, CurrentValue = true, Flag = "FusionKeepOne",
    Callback = function(v) FU.KeepOne = v end })
fMore:CreateCheckbox({ Name = "Use Equipped Pets Too", Icon = "user-check", IconColor = Aozora.Colors.gray, CurrentValue = false, Flag = "FusionUseEquipped",
    Callback = function(v) FU.UseEquipped = v end })
fMore:CreateCheckbox({ Name = "Use Enchanted Pets", Icon = "wand-sparkles", IconColor = Aozora.Colors.purple, CurrentValue = false, Flag = "FusionUseEnchanted",
    Callback = function(v) FU.UseEnchanted = v end })
fMore:CreateCheckbox({ Name = "Auto Claim", Icon = "gift", IconColor = Aozora.Colors.yellow, CurrentValue = true, Flag = "FusionAutoClaim",
    Callback = function(v) FU.AutoClaim = v end })
fMore:CreateCheckbox({ Name = "Go to Machine If Needed", Icon = "map-pin", IconColor = Aozora.Colors.blue, CurrentValue = true, Flag = "FusionGoTo",
    Callback = function(v) FU.GoToMachine = v end })
fMore:CreateCheckbox({ Name = "Come Back After", Icon = "undo-2", IconColor = Aozora.Colors.teal, CurrentValue = true, Flag = "FusionReturn",
    Callback = function(v) FU.ReturnAfter = v end })

-- 選んでいるパネルだけ見せる
for name, fold in pairs(panels) do
    pcall(function() fold:SetVisible(name == currentPanel) end)
end
task.defer(function() task.wait(0.2) updateGallery3DIcons() end)

-- 持っているペットが変わったらギャラリーを作り直す
local dSig, rSig = "", ""
live(2, function()
    local dItems = petItems("Golden", D.PerCraft, D)
    local rItems = petItems("Diamond", R.PerFuse, R)
    local ds, rs = signature(dItems), signature(rItems)
    if ds == dSig and rs == rSig then return nil end
    local dChanged, rChanged = ds ~= dSig, rs ~= rSig
    dSig, rSig = ds, rs
    return function()
        if dChanged then pcall(function() dGallery:Refresh(dItems, true) end) end
        if rChanged then pcall(function() rGallery:Refresh(rItems, true) end) end
        task.delay(0.1, updateGallery3DIcons)
    end
end)
end)

-- ========================================================================
-- Enchant: 欲しいエンチャントが付くまで自動で回す
-- ========================================================================
run(function()
local EnchTab = Window:CreateTab({ Name = "Enchant", Desc = "auto enchant pets", Icon = "wand-sparkles" })
local E = Enchant
Golden.ExtraGalleries = Golden.ExtraGalleries or {}

-- フィルターに使えるエンチャント (強い順)
local ENCHANT_NAMES = {}
run(function()
    local c = Mod.EnchantConfig
    if not (c and type(c.Enchants) == "table") then return end
    local list = {}
    for name, def in pairs(c.Enchants) do
        local ok, filterable = pcall(c.IsFilterable, name)
        if ok and filterable then table.insert(list, { Name = name, Rank = def.Rank or 1 }) end
    end
    table.sort(list, function(a, b)
        if a.Rank ~= b.Rank then return a.Rank > b.Rank end
        return a.Name < b.Name
    end)
    for _, e in ipairs(list) do table.insert(ENCHANT_NAMES, e.Name) end
end)
if #ENCHANT_NAMES == 0 then ENCHANT_NAMES = { L("(EnchantConfig を読めません)") } end

-- ギャラリー: 装備中 + Golden 以上のペット (1 体ずつ。最大 60)
local function petItems()
    local data = getPlayerData()
    local owned = data and data.Pets and data.Pets.Owned or {}
    local equipped = {}
    for _, id in pairs(data and data.Pets and data.Pets.Equipped or {}) do equipped[id] = true end
    local list = {}
    for id, pet in pairs(owned) do
        if type(pet) == "table" and pet.Frozen == nil and (equipped[id] or (pet.Tier and pet.Tier ~= "Normal")) then
            local img = getPetImage(pet.Name)
            local tier = pet.Tier or "Normal"
            table.insert(list, {
                Id = id, Name = tostring(pet.Name), Pet = pet.Name, Tier = tier, Pixelated = false,
                Desc = (equipped[id] and "★ " or "") .. (pet.Enchant and tostring(pet.Enchant) or tier),
                Tag = pet.Enchant and E.Targets[pet.Enchant] and Aozora.Colors.green or nil,
                Image = (img and img ~= "" and not string.find(img, "102331087345952")) and img or "",
                _eq = equipped[id] and 1 or 0,
            })
        end
    end
    table.sort(list, function(a, b)
        if a._eq ~= b._eq then return a._eq > b._eq end
        if a.Name ~= b.Name then return a.Name < b.Name end
        return tostring(a.Id) < tostring(b.Id)
    end)
    while #list > 60 do table.remove(list) end
    if #list == 0 then table.insert(list, { Id = "None", Name = "No Pets", Desc = L("装備するか Golden を作る"), Image = "" }) end
    return list
end

local statusCard = EnchTab:CreateParagraph({ Title = "○ off", Content = L("欲しいエンチャントが付くまで回します。") })
live(1, function()
    local list = {}
    pcall(function() list = E.Jobs() end)
    local data = getPlayerData()
    local gems = data and data.Currencies and data.Currencies.Gems or 0
    local wanted = {}
    for name, on in pairs(E.Targets) do if on then table.insert(wanted, name) end end
    table.sort(wanted)
    local title = E.Enabled and ("● " .. tostring(E.Status)) or "○ off"
    local content = table.concat({
        "🎯 " .. (#wanted > 0 and table.concat(wanted, ", ") or L("欲しいエンチャントを選んでください")),
        string.format(L("残り %d 体  ·  付いた %d  ·  %d 回  ·  Gems %s"), #list, E.Matched, E.Rolls, formatNumber(gems)),
        E.LastResult and (L("最後: ") .. tostring(E.LastResult)) or "",
    }, "\n")
    return function() statusCard:Set({ Title = title, Content = content }) end
end)

EnchTab:CreateToggle({
    Name = "Auto Enchant", Icon = "wand-sparkles", IconColor = Aozora.Colors.purple, CurrentValue = false, Flag = "AutoEnchant",
    Desc = L("付くまで回す → 次のペット"),
    Callback = function(v) E.Enabled = v if v then E.Done = {} E.Status = L("準備中") end end,
})
EnchTab:CreateDropdown({
    Name = "Wanted Enchants", Icon = "target", IconColor = Aozora.Colors.pink, Options = ENCHANT_NAMES, MultipleOptions = true,
    CurrentOption = {}, Flag = "EnchantTargets", Desc = L("どれか 1 つが付いたら止まる"),
    Callback = function(list)
        if type(list) ~= "table" then return end
        local map = {}
        for _, name in ipairs(list) do map[name] = true end
        E.Targets = map
        E.Done = {}
    end,
})
EnchTab:CreateSegment({
    Name = "Which Pets", Icon = "sliders-horizontal", IconColor = Aozora.Colors.gray, Options = { "Equipped Pets", "Selected Pet" },
    CurrentOption = "Equipped Pets", Flag = "EnchantPetMode",
    Callback = function(v) if type(v) == "string" then E.PetMode = v E.Done = {} end end,
})
local eGallery = EnchTab:CreateGallery({
    Name = "Pet to Enchant", Search = true, AllowNone = true, Flag = "EnchantPetGallery", Items = petItems(),
    DependsOn = { Flag = "EnchantPetMode", Value = "Selected Pet" },
    Callback = function(id) E.SelectedPet = (id and id ~= "None") and id or nil E.Done = {} end,
})
table.insert(Golden.ExtraGalleries, { Title = "Pet to Enchant", Gallery = eGallery })
EnchTab:CreateSegment({
    Name = "Slot", Icon = "columns-2", IconColor = Aozora.Colors.gray, Options = { "Slot 1", "Slot 2", "Both" }, CurrentOption = "Slot 1",
    Flag = "EnchantSlot", Desc = L("スロット 2 は 2 つ持てるペットだけ"),
    Callback = function(v) if type(v) == "string" then E.Slot = v E.Done = {} end end,
})

local eMore = EnchTab:CreateCollapsible({ Name = "options", Open = false })
eMore:CreateCheckbox({ Name = "Replace Rare Enchants", Icon = "triangle-alert", IconColor = Aozora.Colors.red, CurrentValue = false, Flag = "EnchantReplaceRare",
    Callback = function(v) E.ReplaceRare = v E.Done = {} end })
eMore:CreateCheckbox({ Name = "Go to Enchant Machine", Icon = "map-pin", IconColor = Aozora.Colors.blue, CurrentValue = true, Flag = "EnchantGoTo",
    Callback = function(v) E.GoToMachine = v end })
eMore:CreateCheckbox({ Name = "Stay Put While Hatching", Icon = "egg", IconColor = Aozora.Colors.yellow, CurrentValue = true, Flag = "EnchantSkipHatch",
    Callback = function(v) E.SkipWhenHatching = v end })
eMore:CreateCheckbox({ Name = "Come Back After", Icon = "undo-2", IconColor = Aozora.Colors.teal, CurrentValue = true, Flag = "EnchantReturn",
    Callback = function(v) E.ReturnAfter = v end })
eMore:CreateSlider({ Name = "Max Minutes per Pet", Icon = "timer", IconColor = Aozora.Colors.gray, Range = { 1, 120 }, Increment = 1, Suffix = " min",
    CurrentValue = 30, Flag = "EnchantMaxMinutes", Callback = function(v) E.MaxMinutes = tonumber(v) or 30 end })
eMore:CreateSlider({ Name = "Retry After", Icon = "hourglass", IconColor = Aozora.Colors.gray, Range = { 10, 600 }, Increment = 10, Suffix = "s",
    CurrentValue = 60, Flag = "EnchantRetry", Callback = function(v) E.RetrySeconds = tonumber(v) or 60 end })
eMore:CreateButton({ Name = "Stop Now", Icon = "square", IconColor = Aozora.Colors.red,
    Callback = function() task.spawn(function() E.Call("AutoStop") E.Call("Claim") end) end })

local eSig = ""
live(3, function()
    local items = petItems()
    local parts = {}
    for _, it in ipairs(items) do table.insert(parts, tostring(it.Id) .. ":" .. tostring(it.Desc)) end
    local sig = table.concat(parts, ";")
    if sig == eSig then return nil end
    eSig = sig
    return function()
        pcall(function() eGallery:Refresh(items, true) end)
        task.delay(0.1, updateGallery3DIcons)
    end
end)
end)
-- ========================================================================
-- Tab: Webhook (Discord 通知)
-- ========================================================================
run(function()
local HookTab = Window:CreateTab({ Name = "Webhook", Desc = "discord notifications", Icon = "webhook" })
local S = Webhook.Settings

HookTab:CreateLabel({
    Text = "...",
    Update = function()
        if S.Url == "" then return L("○ URL を入れてください") end
        if not Webhook:IsValidUrl() then return L("! 保存した URL の形が正しくありません") end
        local last = Webhook.LastSentAt and string.format("  ·  last %ds ago", math.floor(os.clock() - Webhook.LastSentAt)) or ""
        return string.format("%s  ·  %s saved  ·  %s%s", S.Enabled and "● on" or "○ off", Webhook:ShortUrl(), Webhook.LastStatus, last)
    end,
    UpdateRate = 1,
})

-- ---- 接続 ----------------------------------------------------------------
HookTab:CreateSection({ Name = "Connection", Icon = "link" })

HookTab:CreateToggle({
    Name = "Enable Webhook",
    Icon = "send",
    IconColor = Aozora.Colors.indigo,
    Desc = L("Discord に通知を送る"),
    CurrentValue = false,
    Flag = "WebhookEnabled",
    Callback = function(v)
        S.Enabled = v
    end,
})

-- 長い URL が欄からはみ出さないよう、確定したら欄は空に戻す (保存済みかどうかは上の行に出る)
HookTab:CreateInput({
    Name = "Webhook URL",
    Icon = "link",
    IconColor = Aozora.Colors.blue,
    Desc = L("貼り付けて Enter"),
    PlaceholderText = "paste URL",
    RemoveTextAfterFocusLost = true,
    Callback = function(text)
        text = tostring(text or ""):gsub("^%s+", ""):gsub("%s+$", "")
        if text == "" then return end
        if Webhook:IsValidUrl(text) then
            Webhook:SetUrl(text, true)
            notify({ Title = "Webhook", Content = L("URL を保存しました (") .. Webhook:ShortUrl() .. ")", Type = "Success", Duration = 3 })
        else
            notify({ Title = "Webhook", Content = L("URL の形が正しくありません (https://discord.com/api/webhooks/...)"), Type = "Warning", Duration = 4 })
        end
    end,
})

HookTab:CreateButton({
    Name = "Clear URL",
    Icon = "trash-2",
    IconColor = Aozora.Colors.red,
    Desc = L("保存した Webhook URL を消す"),
    Callback = function()
        Webhook:SetUrl("", true)
        notify({ Title = "Webhook", Content = L("URL を消しました"), Type = "Info", Duration = 2 })
    end,
})

HookTab:CreateButton({
    Name = "Send Test",
    Icon = "flask-conical",
    IconColor = Aozora.Colors.green,
    Style = "Primary",
    Desc = L("テストを送る"),
    Callback = function()
        task.spawn(function()
            local ok, info = Webhook:Test()
            notify({
                Title = ok and "Webhook connected" or "Webhook failed",
                Content = ok and L("Discord にテストを送りました") or tostring(info),
                Type = ok and "Success" or "Error",
                Duration = 3,
            })
        end)
    end,
})

-- ---- ハッチ通知 ------------------------------------------------------------
HookTab:CreateSection({ Name = "Hatch Alerts", Icon = "sparkles" })

HookTab:CreateDropdown({
    Name = "Min Rarity",
    Icon = "gem",
    IconColor = Aozora.Colors.purple,
    Desc = L("このレア度以上で送る"),
    Options = { "Legendary", "Mythical", "Godly", "Secret" },
    CurrentOption = "Mythical",
    Flag = "WebhookMinRarity",
    Callback = function(v)
        if type(v) == "string" then S.MinRarity = v end
    end,
})

HookTab:CreateToggle({
    Name = "Golden & Shiny",
    Icon = "star",
    IconColor = Aozora.Colors.yellow,
    Desc = L("Golden / Shiny も送る"),
    CurrentValue = false,
    Flag = "WebhookTierAlerts",
    Callback = function(v)
        S.TierAlerts = v
    end,
})

HookTab:CreateToggle({
    Name = "Ping on Secret",
    Icon = "at-sign",
    IconColor = Aozora.Colors.pink,
    Desc = L("シークレットの時にメンションする"),
    CurrentValue = true,
    Flag = "WebhookPing",
    Callback = function(v)
        S.Ping = v
    end,
})

HookTab:CreateInput({
    Name = "Ping User ID",
    Icon = "user",
    IconColor = Aozora.Colors.gray,
    Desc = L("空なら @everyone"),
    PlaceholderText = "@everyone",
    Numeric = true,
    Flag = "WebhookPingUserId",
    DependsOn = "WebhookPing",
    Callback = function(text)
        S.PingUserId = tostring(text or "")
    end,
})

-- ---- サマリー --------------------------------------------------------------
HookTab:CreateSection({ Name = "Summary", Icon = "chart-column" })

HookTab:CreateToggle({
    Name = "Session Summary",
    Icon = "clock",
    IconColor = Aozora.Colors.teal,
    Desc = L("まとめを定期的に送る"),
    CurrentValue = false,
    Flag = "WebhookSummary",
    Callback = function(v)
        S.Summary = v
    end,
})

HookTab:CreateSlider({
    Name = "Every",
    Icon = "timer",
    IconColor = Aozora.Colors.orange,
    Range = { 5, 120 },
    Increment = 5,
    Suffix = " min",
    CurrentValue = 30,
    Flag = "WebhookSummaryMinutes",
    DependsOn = "WebhookSummary",
    Callback = function(v)
        S.SummaryMinutes = math.max(1, math.floor(tonumber(v) or 30))
    end,
})

HookTab:CreateButton({
    Name = "Send Summary Now",
    Icon = "send",
    IconColor = Aozora.Colors.blue,
    Callback = function()
        if not S.Enabled or not Webhook:IsValidUrl() then
            notify({ Title = "Webhook", Content = L("Enable Webhook と URL を先に設定してください"), Type = "Warning", Duration = 3 })
            return
        end
        Webhook:SendSummary()
        notify({ Title = "Webhook", Content = L("サマリーを送ります"), Type = "Info", Duration = 2 })
    end,
})

-- ---- そのほか --------------------------------------------------------------
local alerts = HookTab:CreateCollapsible({ Name = "feature alerts (diamond · rainbow · enchant · fishing ...)", Open = false })
for _, e in ipairs({
    { "Rainbow", "Rainbow Claimed", "rainbow", "pink" },
    { "Diamond", "Diamond Crafted", "gem", "blue" },
    { "Enchant", "Enchant Matched", "wand-sparkles", "purple" },
    { "Fishing", "Fishing Catches", "fish", "teal" },
    { "Defense", "Pet Defense Result", "shield", "green" },
    { "Honey", "Honey Pot Claimed", "cooking-pot", "yellow" },
    { "Fusion", "Secret Fusion", "atom", "red" },
    { "Expedition", "Expedition Returned", "sailboat", "teal" },
    { "Island", "Island Unlocked", "map", "green" },
}) do
    local key = e[1]
    alerts:CreateCheckbox({
        Name = e[2], Icon = e[3], IconColor = Aozora.Colors[e[4]] or Aozora.Colors.gray,
        CurrentValue = S.Events[key] ~= false, Flag = "WebhookEvt" .. key,
        Callback = function(v) S.Events[key] = v end,
    })
end
alerts:CreateCheckbox({ Name = "Ping on Rare Events", Icon = "at-sign", IconColor = Aozora.Colors.pink, CurrentValue = true, Flag = "WebhookPingRare",
    Callback = function(v) S.PingRareEvents = v end })

local sumMore = HookTab:CreateCollapsible({ Name = "summary contents", Open = false })
sumMore:CreateCheckbox({ Name = "Feature Stats", Icon = "list-checks", IconColor = Aozora.Colors.teal, CurrentValue = true, Flag = "WebhookFeatureStats",
    Callback = function(v) S.FeatureStats = v end })
sumMore:CreateCheckbox({ Name = "Currencies", Icon = "coins", IconColor = Aozora.Colors.yellow, CurrentValue = true, Flag = "WebhookCurrencies",
    Callback = function(v) S.Currencies = v end })
sumMore:CreateCheckbox({ Name = "Send Without Hatching", Icon = "clock", IconColor = Aozora.Colors.gray, CurrentValue = false, Flag = "WebhookSummaryAlways",
    Callback = function(v) S.SummaryAlways = v end })

HookTab:CreateSection({ Name = "Other", Icon = "settings-2" })

HookTab:CreateToggle({
    Name = "Auto Golden Finished",
    Icon = "crown",
    IconColor = Aozora.Colors.yellow,
    Desc = L("Auto Golden が終わった時"),
    CurrentValue = true,
    Flag = "WebhookGoldenDone",
    Callback = function(v)
        S.GoldenDone = v
    end,
})

HookTab:CreateToggle({
    Name = "Show Username",
    Icon = "user-round",
    IconColor = Aozora.Colors.gray,
    Desc = L("ユーザー名を入れる"),
    CurrentValue = false,
    Flag = "WebhookShowUsername",
    Callback = function(v)
        S.ShowUsername = v
    end,
})
end)

-- ------------------------------------------------------------------------
-- Dynamic Progression Watcher (リバース・卵・ペットギャラリーの動的更新)
-- ------------------------------------------------------------------------
task.spawn(function()
    while scriptRunning do
        task.wait(1.5)

        -- 1. リバーススロットの更新
        local currentUnlocked = getUnlockedSlotCount()
        if currentUnlocked ~= Farm.LastSlotCount then
            Farm.LastSlotCount = currentUnlocked
            local newOptions = {}
            for i = 1, math.max(currentUnlocked, 1) do
                local amt = getRebirthSlotInfo(i)
                table.insert(newOptions, string.format("Slot %d (+%s)", i, formatNumber(amt)))
            end
            if RebirthSlotDropdown and RebirthSlotDropdown.Refresh then
                pcall(function()
                    RebirthSlotDropdown:Refresh(newOptions, true)
                end)
            end
        end

        -- 2. 解放卵リストの更新
        local currentEggs = getUnlockedEggs()
        if #currentEggs ~= Hatch.LastEggCount then
            Hatch.LastEggCount = #currentEggs
            local newEggOptions = {}
            for _, egg in ipairs(currentEggs) do
                table.insert(newEggOptions, string.format("%s ($%s)", egg.Name, formatNumber(egg.Price)))
            end
            if #newEggOptions == 0 then
                table.insert(newEggOptions, "Basic ($100)")
            end
            if EggDropdown and EggDropdown.Refresh then
                pcall(function()
                    EggDropdown:Refresh(newEggOptions, true)
                end)
            end
        end

        -- 3. ペットインベントリ（ギャラリー & ドロップダウン）の動的更新
        -- (pairs の順番は毎回同じとは限らないので、名前で並べてから比べる。
        --  並べないと中身が同じでも毎回ギャラリーを作り直していた)
        local currentPetMap = getOwnedNormalPets()
        local sigParts = {}
        for name, info in pairs(currentPetMap) do
            table.insert(sigParts, name .. ":" .. info.Count)
        end
        table.sort(sigParts)
        local currentSig = table.concat(sigParts, ";")
        if currentSig ~= Golden.LastSig then
            Golden.LastSig = currentSig
            local newGalleryItems = buildGalleryItems(currentPetMap)
            if Golden.Gallery and Golden.Gallery.Refresh then
                pcall(function()
                    Golden.Gallery:Refresh(newGalleryItems, true)
                end)
                task.defer(function()
                    task.wait(0.08)
                    updateGallery3DIcons()
                end)
            end
            if Golden.Dropdown and Golden.Dropdown.Refresh then
                local newOptions = buildPetDropdownOptions()
                pcall(function()
                    Golden.Dropdown:Refresh(newOptions, true)
                end)
            end
        end

        -- 4. ギャラリーの 3D アイコン保守 (ストリーミング遅延やタブ切替時の自動マウント)
        -- (ハッチトラッカーは自分のループで更新する)
        pcall(updateGallery3DIcons)
    end
end)

-- ========================================================================
-- Settings: UI の設定 / 画面に出すもの / 設定ファイル / スクリプトを止める
-- ========================================================================
-- 他のタブのスイッチと同じ値を持つ「もう 1 つのスイッチ」(どちらを押しても両方が切り替わる)
local function mirrorToggle(parent, flag, o)
    local real = Aozora.Flags[flag]
    if not real then return nil end
    local function current()
        local ok, v = pcall(function() return real:Get() end)
        return ok and v == true
    end
    local m
    m = parent:CreateToggle({
        Name = o.Name, Icon = o.Icon, IconColor = o.Color, Desc = o.Desc, CurrentValue = current(),
        Flag = "Mirror_" .. flag .. "_" .. tostring(o.Where or "home"), -- 割り当てたキーを保存するため
        Callback = function(v)
            if current() ~= v then real:Set(v) end
        end,
    })
    if real.OnChanged then
        real:OnChanged(function(v)
            -- どのスレッドから切り替わっても UI のループで反映する
            onUi(function()
                if m and m.Set then
                    local ok, mv = pcall(function() return m:Get() end)
                    if not ok or mv ~= (v == true) then m:Set(v == true, true) end
                end
            end)
        end)
    end
    return m
end

run(function()
local Settings = Window:CreateTab({ Name = "Settings", Desc = "ui · hud · configs", Icon = "settings" })
Settings:CreateSection({ Name = "Language", Icon = "languages" })
Settings:CreateDropdown({
    Name = "Language", Icon = "languages", IconColor = Aozora.Colors.blue,
    Options = { "Auto", "日本語", "English" },
    CurrentOption = Lang.Pref == "ja" and "日本語" or (Lang.Pref == "en" and "English" or "Auto"),
    Desc = L("表示する言語 (変えたら入れ直し)"),
    Callback = function(v)
        local code = v == "日本語" and "ja" or (v == "English" and "en" or "auto")
        if code == Lang.Pref then return end
        Lang.Pref = code
        pcall(function()
            if type(writefile) ~= "function" then return end
            if type(isfolder) == "function" and type(makefolder) == "function" and not isfolder("Larphub") then makefolder("Larphub") end
            writefile("Larphub/language.txt", code)
        end)
        notify({ Title = "Language", Content = L("言語を変えました。スクリプトを入れ直すと反映されます"), Type = "Info", Duration = 4 })
    end,
})
Settings:CreateSection({ Name = "World", Icon = "orbit" })
Settings:CreateToggle({
    Name = "Stay In Current World", Icon = "shield-check", IconColor = Aozora.Colors.green, CurrentValue = true, Flag = "WorldGuard",
    Desc = L("今いる世界の外へは移動しない"),
    Callback = function(v) World.Guard = v end,
})
Settings:CreateUISettings({ Groupbox = true }) -- 大きさ・透明度・ぼかし・アニメ速度・通知の位置 など

Settings:CreateSection({ Name = "On Screen", Icon = "monitor" })
mirrorToggle(Settings, "HatchTrackerVisible", { Name = "Hatch Tracker", Icon = "egg", Color = Aozora.Colors.orange, Desc = L("ヘッダーをドラッグで移動"), Where = "settings" })
Settings:CreateToggle({
    Name = "Watermark", Icon = "type", IconColor = Aozora.Colors.blue, CurrentValue = true, Flag = "ShowWatermark",
    Callback = function(v) if Watermark then Watermark:SetVisible(v) end end,
})
Settings:CreateToggle({
    Name = "Keybind List", Icon = "keyboard", IconColor = Aozora.Colors.gray, CurrentValue = true, Flag = "ShowKeybinds",
    Callback = function(v) if Window.KeybindList then Window.KeybindList:SetVisible(v) end end,
})
Settings:CreateToggle({
    Name = "Only Active Keys", Icon = "filter", IconColor = Aozora.Colors.green, CurrentValue = false, Flag = "OnlyActiveKeys",
    DependsOn = "ShowKeybinds",
    Callback = function(v) if Window.KeybindList then Window.KeybindList:SetOnlyActive(v) end end,
})

Settings:CreateSection({ Name = "Keybinds", Icon = "keyboard" })
Settings:CreateParagraph({
    Title = L("キーの割り当て"),
    Content = L("スイッチを右クリックしてキーを押すと割り当て。\n")
        .. L("外す時は札を右クリック → Backspace。\n")
        .. L("Esc でキャンセル。"),
})
Settings:CreateButton({
    Name = "Clear All Keybinds",
    Icon = "eraser",
    IconColor = Aozora.Colors.red,
    Desc = L("キーを全部外す"),
    Callback = function()
        local cleared = 0
        for _, el in pairs(Aozora.Flags) do
            if type(el) == "table" and el.GetKey and el.SetKey then
                local ok, key = pcall(function() return el:GetKey() end)
                if ok and key ~= nil then
                    pcall(function() el:SetKey(nil) end)
                    cleared = cleared + 1
                end
            end
        end
        notify({ Title = "Keybinds", Content = string.format(L("%d 個のキーを外しました"), cleared), Type = "Info", Duration = 2.5 })
    end,
})

Settings:CreateSection({ Name = "Script", Icon = "power" })
Settings:CreateButton({
    Name = "Search Everything", Icon = "command", IconColor = Aozora.Colors.indigo, Desc = L("Ctrl + K でも開ける"),
    Callback = function() Window:OpenPalette() end,
})
Settings:CreateButton({
    Name = "Unload Script", Icon = "power", IconColor = Aozora.Colors.red, Style = "Danger",
    Callback = function()
        Window:Confirm({
            Title = "unload larphub?", Content = L("全部止めて閉じる"),
            ConfirmText = "Unload", CancelText = "Cancel", Danger = true,
            Callback = function()
                if getgenv and getgenv().LarphubCleanup then
                    pcall(getgenv().LarphubCleanup)
                end
            end,
        })
    end,
})

Settings:CreateConfigManager({ Name = "configs" }) -- 名前を付けて保存 / 読込 / 削除 / オートセーブ
end)

-- ========================================================================
-- 共通: ゲームの Remote / モジュール、場所へ行って用事を済ませる
-- ========================================================================
run(function()
-- RemoteServices.<service>.RF/RE.<name>
Travel.Remote = function(service, kind, name)
    local s = RemoteServices and RemoteServices:FindFirstChild(service)
    local f = s and s:FindFirstChild(kind)
    return f and f:FindFirstChild(name)
end
-- RF を呼ぶ (失敗したら nil)
Travel.Invoke = function(service, name, ...)
    local r = Travel.Remote(service, "RF", name)
    if not r then return nil end
    return isolated(r.InvokeServer, r, ...)
end
-- ReplicatedStorage の下のモジュールを require ("Shared.Items.BoostConfig" のように書く)
Travel.Module = function(path)
    local cur = ReplicatedStorage
    for part in string.gmatch(path, "[^%.]+") do
        cur = cur and cur:FindFirstChild(part)
    end
    if not (cur and cur:IsA("ModuleScript")) then return nil end
    local m = isolated(require, cur)
    return m
end
-- 解放済みの島か
Travel.IslandOpen = function(island, data)
    if island == "Spawn" then return true end
    data = data or getPlayerData()
    local map = data and type(data.Progression) == "table" and data.Progression.UnlockedIslands
    return type(map) == "table" and map[island] == true
end
-- 物の横 (少し離れた床の上) に立つ CFrame
Travel.Beside = function(obj, gap)
    local cf, size
    if obj:IsA("BasePart") then cf, size = obj.CFrame, obj.Size else cf, size = obj:GetBoundingBox() end
    local look = cf.LookVector * Vector3.new(1, 0, 1)
    look = look.Magnitude > 0.1 and look.Unit or Vector3.new(0, 0, 1)
    local pos = cf.Position + look * (math.max(size.X, size.Z) / 2 + (gap or 5))
    pos = Vector3.new(pos.X, cf.Position.Y - size.Y / 2 + 3, pos.Z)
    return CFrame.new(pos, Vector3.new(cf.Position.X, pos.Y, cf.Position.Z))
end
-- 床の Part の上に立つ CFrame
Travel.OnTop = function(part)
    return CFrame.new(part.Position + Vector3.new(0, part.Size.Y / 2 + 3, 0))
end
-- InteractableId で NPC などを探す
Travel.Interactable = function(id)
    for _, v in ipairs(CollectionService:GetTagged("Interactable")) do
        if v:GetAttribute("InteractableId") == id and v:IsDescendantOf(Workspace) and (v:IsA("BasePart") or v:IsA("Model")) then
            return v
        end
    end
    return nil
end
-- find() が返す場所へ行って fn() を呼ぶ。見つからなければ islands の島を順に回って探す
--   back = true なら終わったら元の場所へ戻る / world: その世界にいる時だけ動く (既定 "Main")
Travel.Go = function(find, islands, fn, back, world)
    if Travel.Busy or Defense.Active then return nil, L("ほかの機能が移動中") end
    if World.Blocked(world or "Main") then return nil, World.BlockText(world or "Main") end
    local hrp = getHRP()
    if not hrp then return nil, L("キャラクターがいません") end
    local home = hrp.CFrame
    Travel.Busy = true
    local ok, a, b = pcall(function()
        local cf = find()
        if not cf then
            for _, island in ipairs(islands or {}) do
                if Travel.IslandOpen(island) then
                    local landing = getIslandLandingCFrame(island)
                    if landing then
                        Machines.MoveTo(landing)
                        local t0 = os.clock()
                        repeat task.wait(0.25) cf = find() until cf or os.clock() - t0 > 6
                        if cf then break end
                    end
                end
            end
        end
        if not cf then return nil, L("場所が見つかりません") end
        Machines.MoveTo(cf)
        task.wait(0.5)
        return fn()
    end)
    if back then
        local h = getHRP()
        if h and (h.Position - home.Position).Magnitude > 3 then
            task.wait(0.2)
            Machines.MoveTo(home)
        end
    end
    Travel.Busy = false
    if not ok then return nil, tostring(a) end
    return a, b
end
end)

-- ========================================================================
-- Items: ポーション / エサ / ギフト・卵 / Relic / Totem
-- ========================================================================
run(function()
local M = {
    ItemCatalog = Travel.Module("Shared.Items.ItemCatalog"),
    BoostConfig = Travel.Module("Shared.Items.BoostConfig"),
    TreatXP = Travel.Module("Shared.Items.TreatXP"),
    PetLevel = Travel.Module("Shared.Pets.PetLevelConfig"),
    ExclusiveEgg = Travel.Module("Shared.Pets.ExclusiveEggConfig"),
    Relic = Travel.Module("Shared.Progression.RelicConfig"),
    Totem = Travel.Module("Shared.Items.TotemConfig"),
}
local I = {
    Potions = false, PotionSet = {},
    Feed = false, FeedSet = nil, FeedPause = 0,
    Gifts = false, Eggs = false, EggSet = nil, EggPause = 0,
    Relic = false, RelicChoice = "Best",
    Totems = false, TotemSet = {}, TotemHatchOnly = true,
    Count = { Potions = 0, Feed = 0, Gifts = 0, Eggs = 0, Totems = 0 },
    Status = { Potions = "-", Feed = "-", Open = "-", Relic = "-", Totems = "-" },
}

local function data() return getPlayerData() end
local function owned(d)
    local items = d and type(d.Items) == "table" and d.Items.Owned
    return type(items) == "table" and items or {}
end
local function catalogGet(name)
    local c = M.ItemCatalog
    return c and c.Get and isolated(c.Get, name) or nil
end
local function locked(name)
    local c = M.ItemCatalog
    if not (c and c.GetLockRemaining) then return false end
    local left = isolated(c.GetLockRemaining, name)
    return (tonumber(left) or 0) > 0
end
local function behavior(name)
    local c = M.ItemCatalog
    if not (c and c.GetBehavior) then return nil end
    local b = isolated(c.GetBehavior, name)
    return type(b) == "table" and b or nil
end

-- ---- 選択肢 -------------------------------------------------------------
local POTIONS = {}
if M.BoostConfig and type(M.BoostConfig.Tradeable) == "table" then
    for name in pairs(M.BoostConfig.Tradeable) do table.insert(POTIONS, name) end
end
if #POTIONS == 0 then
    POTIONS = { "Luck Potion I", "Luck Potion II", "Coins Potion I", "Coins Potion II", "Gems Potion I", "Gems Potion II",
        "Small Luck Potion", "Small Coins Potion", "Small Gems Potion", "Shiny Potion", "Golden Potion", "Level Potion" }
end
table.sort(POTIONS)
local POTION_DEFAULT = { "Luck Potion I", "Luck Potion II", "Coins Potion I", "Coins Potion II", "Gems Potion I", "Gems Potion II" }

local TREATS = {}
pcall(function()
    for name, def in pairs(isolated(M.ItemCatalog.GetAll) or {}) do
        local mutation = type(def.data) == "table" and def.data.Mutation ~= nil
        local b = behavior(name)
        if type(def.XP) == "number" and not mutation and (b == nil or b.Availability == "Active") then
            table.insert(TREATS, name)
        end
    end
end)
table.sort(TREATS)

local EGGS = {}
if M.ExclusiveEgg and type(M.ExclusiveEgg.Definitions) == "table" then
    for name in pairs(M.ExclusiveEgg.Definitions) do
        local b = behavior(name)
        if b == nil or b.Availability == "Active" then table.insert(EGGS, name) end
    end
end
if #EGGS == 0 then EGGS = { "Chronos Egg", "Halloween Egg", "Crimson Egg" } end
table.sort(EGGS)

local RELIC_KEYS, RELIC_NAMES = {}, { "Best" }
local RELIC_BEST = { "HolyGrail", "SecretRing", "HatchRing", "EnchantRing", "TapRing", "GoldenRing" }
if M.Relic and type(M.Relic.Order) == "table" then
    for _, key in ipairs(M.Relic.Order) do
        local def = M.Relic.Relics[key]
        local name = def and def.Name or key
        RELIC_KEYS[name] = key
        table.insert(RELIC_NAMES, name)
    end
end

local TOTEMS, TOTEM_NAMES = {}, {}
if type(M.Totem) == "table" then
    for key, def in pairs(M.Totem) do
        local name = def.DisplayName or key
        TOTEMS[name] = key
        table.insert(TOTEM_NAMES, name)
    end
end
table.sort(TOTEM_NAMES)


-- 選択の初期値 (ドロップダウンの初期値ではコールバックが呼ばれないので、ここで入れておく)
for _, n in ipairs(POTION_DEFAULT) do I.PotionSet[n] = true end
local TOTEM_DEFAULT = {}
for _, n in ipairs(TOTEM_NAMES) do
    if TOTEMS[n] ~= "TotemOfRebirths" and TOTEMS[n] ~= "TotemOfClicks" then
        table.insert(TOTEM_DEFAULT, n)
        I.TotemSet[TOTEMS[n]] = true
    end
end

-- ---- Auto Use Potions ---------------------------------------------------
-- 持っていて効果が切れている物を飲む (data.Boosts = 持っている数、data.ActiveBoosts = 残り秒)
function I.UsePotions()
    local d = data()
    if not d then return end
    local boosts = type(d.Boosts) == "table" and d.Boosts or {}
    local active = type(d.ActiveBoosts) == "table" and d.ActiveBoosts or {}
    local used = 0
    for name in pairs(I.PotionSet) do
        if not I.Potions then break end
        if (tonumber(boosts[name]) or 0) > 0 and (tonumber(active[name]) or 0) <= 1 then
            local res = Travel.Invoke("BoostService", "Use", name)
            if type(res) == "table" and res.Success == true then
                used = used + 1
                I.Count.Potions = I.Count.Potions + 1
            end
            task.wait(0.6)
        end
    end
    I.Status.Potions = used > 0 and string.format(L("%d 個飲みました"), used) or L("効果は続いています")
end

-- ---- Auto Feed Pets -----------------------------------------------------
-- 付けているペットのうち最大レベルでないものに、レベルを上げるお菓子をあげる
local function feedAmount(def, pet, maxLevel, have)
    local tx = M.TreatXP
    if not tx then return 1 end
    local ok, n = pcall(function()
        local info = { Name = pet.Name, Rarity = pet.Rarity or "Common", Tier = pet.Tier, Level = pet.Level or 1, XP = pet.XP or 0 }
        return tx.GetAmountFor(def, info, tx.GetXPToLevel(info, maxLevel))
    end)
    n = ok and math.floor(tonumber(n) or 1) or 1
    return math.clamp(n, 1, have)
end
function I.FeedPets()
    if os.clock() < I.FeedPause then return end
    local d = data()
    local pets = d and type(d.Pets) == "table" and d.Pets
    if not pets then return end
    local items = owned(d)
    local treats = {}
    for _, name in ipairs(TREATS) do
        local have = tonumber(items[name]) or 0
        if have > 0 and (I.FeedSet == nil or I.FeedSet[name]) and not locked(name) then
            local def = catalogGet(name)
            if def then table.insert(treats, { Name = name, Def = def, Have = have }) end
        end
    end
    if #treats == 0 then I.Status.Feed = L("あげるお菓子がありません") return end
    table.sort(treats, function(a, b) return (a.Def.XP or 0) < (b.Def.XP or 0) end)
    local fed, maxed = 0, 0
    for _, id in pairs(type(pets.Equipped) == "table" and pets.Equipped or {}) do
        if not I.Feed then break end
        local pet = type(pets.Owned) == "table" and pets.Owned[id]
        if type(pet) == "table" then
            local maxLevel = math.huge
            if M.PetLevel and M.PetLevel.GetMaxLevel then
                local ok, v = pcall(M.PetLevel.GetMaxLevel, pet.Rarity or "Common")
                if ok and tonumber(v) then maxLevel = tonumber(v) end
            end
            if (pet.Level or 1) >= maxLevel then
                maxed = maxed + 1
            else
                local t = nil
                for _, c in ipairs(treats) do if c.Have > 0 then t = c break end end
                if not t then break end
                local amount = feedAmount(t.Def, pet, maxLevel, t.Have)
                local res = Travel.Invoke("ItemService", "UseOnPet", { Item = t.Name, PetId = id, Amount = amount })
                if type(res) == "table" and res.Success == true then
                    t.Have = t.Have - amount
                    fed = fed + 1
                    I.Count.Feed = I.Count.Feed + amount
                elseif type(res) == "table" and res.Error == "PetLevelingLocked" then
                    I.FeedPause = os.clock() + 300
                    I.Status.Feed = L("ペットのレベル上げはまだ解放されていません (橋を渡ると解放)")
                    return
                end
                task.wait(0.5)
            end
        end
    end
    I.Status.Feed = fed > 0 and string.format(L("%d 体にあげました"), fed) or (maxed > 0 and L("付けているペットは最大レベル") or L("待機中"))
end

-- ---- Auto Open Gifts / Exclusive Eggs ----------------------------------
function I.OpenThings()
    local d = data()
    if not d then return end
    local items = owned(d)
    local opened = {}
    if I.Gifts then
        for name, have in pairs(items) do
            local b = behavior(name)
            if b and b.Kind == "Gift" and b.Availability == "Active" and (tonumber(have) or 0) > 0 and not locked(name) then
                local amount = math.min(tonumber(have) or 1, 10)
                local res = Travel.Invoke("GiftService", "OpenGift", { Gift = name, Amount = amount })
                if not (type(res) == "table" and res.Success ~= false) and amount > 1 then
                    amount = 1
                    res = Travel.Invoke("GiftService", "OpenGift", { Gift = name, Amount = 1 })
                end
                if type(res) == "table" and res.Success ~= false then
                    I.Count.Gifts = I.Count.Gifts + amount
                    table.insert(opened, name)
                end
                task.wait(0.8)
            end
        end
    end
    if I.Eggs and os.clock() >= I.EggPause then
        local fails = 0
        for _, name in ipairs(EGGS) do
            local have = tonumber(items[name]) or 0
            if have > 0 and (I.EggSet == nil or I.EggSet[name]) and not locked(name) then
                local res = Travel.Invoke("EggService", "OpenExclusiveEgg", { Egg = name, Amount = 1 })
                if type(res) == "table" and res.Success == true then
                    I.Count.Eggs = I.Count.Eggs + 1
                    table.insert(opened, name)
                else
                    fails = fails + 1
                end
                task.wait(1.5)
            end
        end
        if fails >= 3 then I.EggPause = os.clock() + 60 end
    end
    if #opened > 0 then I.Status.Open = L("開けた: ") .. table.concat(opened, ", ") end
end

-- ---- Auto Equip Relic ---------------------------------------------------
function I.EquipRelic()
    local d = data()
    local mastery = d and type(d.Mastery) == "table" and d.Mastery
    if not mastery then return end
    local inv = type(mastery.RelicInventory) == "table" and mastery.RelicInventory or {}
    local want = nil
    if I.RelicChoice == "Best" then
        for _, key in ipairs(RELIC_BEST) do
            if inv[key] == true then want = key break end
        end
    else
        local key = RELIC_KEYS[I.RelicChoice] or I.RelicChoice
        if inv[key] == true then want = key end
    end
    if not want then I.Status.Relic = L("付けられる Relic がありません (Mastery で手に入ります)") return end
    if mastery.EquippedRelic == want then I.Status.Relic = L("付けています: ") .. want return end
    local res = Travel.Invoke("MasteryService", "EquipRelic", { Name = want })
    I.Status.Relic = (type(res) == "table" and res.Success == true) and (L("付けました: ") .. want) or L("付けられませんでした")
end

-- ---- Auto Place Totems --------------------------------------------------
local function groundBelow(hrp)
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = { LocalPlayer.Character }
    local hit = Workspace:Raycast(hrp.Position, Vector3.new(0, -30, 0), params)
    return hit and hit.Position or (hrp.Position - Vector3.new(0, 3, 0))
end
function I.PlaceTotems()
    if I.TotemHatchOnly and not Hatch.Enabled then I.Status.Totems = L("Auto Hatch が OFF なので待機中") return end
    if Travel.Busy then return end
    local hrp = getHRP()
    local d = data()
    if not (hrp and d) then return end
    local items = owned(d)
    local active = Travel.Invoke("ItemService", "GetActiveTotems")
    local mine = {}
    local count = 0
    for _, t in pairs(type(active) == "table" and active or {}) do
        if type(t) == "table" and t.OwnerId == LocalPlayer.UserId then
            count = count + 1
            table.insert(mine, t)
        end
    end
    local placed = 0
    for key in pairs(I.TotemSet) do
        if count >= 5 then break end
        local cfg = M.Totem and M.Totem[key]
        if (tonumber(items[key]) or 0) > 0 and cfg then
            local near = false
            for _, t in ipairs(mine) do
                if t.TotemName == key and typeof(t.Position) == "Vector3" and (t.Position - hrp.Position).Magnitude <= (cfg.Range or 12) then
                    near = true
                    break
                end
            end
            if not near then
                local res = Travel.Invoke("ItemService", "PlaceTotem", { TotemName = key, Position = groundBelow(hrp) })
                if type(res) == "table" and res.Success == true then
                    placed = placed + 1
                    count = count + 1
                    I.Count.Totems = I.Count.Totems + 1
                elseif type(res) == "table" and (res.Error == "TotemLimit" or res.Error == "ServerLimit" or res.Error == "AreaLimit") then
                    I.Status.Totems = L("これ以上置けません (") .. tostring(res.Error) .. ")"
                    return
                end
                task.wait(0.5)
            end
        end
    end
    I.Status.Totems = placed > 0 and string.format(L("%d 個置きました"), placed) or string.format(L("置いている数: %d / 5"), count)
end

-- ---- ループ -------------------------------------------------------------
task.spawn(function()
    local last = {}
    local function due(key, every)
        if os.clock() - (last[key] or 0) >= every then last[key] = os.clock() return true end
        return false
    end
    while scriptRunning do
        if I.Potions and due("p", 3) then pcall(I.UsePotions) end
        if I.Feed and due("f", 8) then pcall(I.FeedPets) end
        if (I.Gifts or I.Eggs) and due("o", 5) then pcall(I.OpenThings) end
        if I.Relic and due("r", 6) then pcall(I.EquipRelic) end
        if I.Totems and due("t", 6) then pcall(I.PlaceTotems) end
        task.wait(0.5)
    end
end)

-- ---- UI -----------------------------------------------------------------
local ItemsTab = Window:CreateTab({ Name = "Items", Desc = "potions · treats · relic · totems", Icon = "backpack" })

ItemsTab:CreateSection({ Name = "Potions", Icon = "flask-round" })
local potionCard = ItemsTab:CreateParagraph({ Title = "○ off", Content = "-" })
live(1, function()
    local d = data()
    local boosts = d and type(d.Boosts) == "table" and d.Boosts or {}
    local active = d and type(d.ActiveBoosts) == "table" and d.ActiveBoosts or {}
    local lines = {}
    for _, name in ipairs(POTION_DEFAULT) do
        local left = tonumber(active[name]) or 0
        table.insert(lines, string.format("%s  ·  x%s%s", name, formatNumber(tonumber(boosts[name]) or 0),
            left > 0 and string.format("  ·  %d:%02d", math.floor(left / 60), math.floor(left % 60)) or ""))
    end
    local title = (I.Potions and "● auto  ·  " or "○ off  ·  ") .. string.format(L("飲んだ数 %d"), I.Count.Potions)
    local content = table.concat(lines, "\n") .. "\n" .. L("状況: ") .. I.Status.Potions
    return function() potionCard:Set({ Title = title, Content = content }) end
end)
ItemsTab:CreateToggle({ Name = "Auto Use Potions", Icon = "flask-round", IconColor = Aozora.Colors.green,
    Desc = L("効果が切れたら飲む"), CurrentValue = false, Flag = "AutoUsePotions",
    Callback = function(v) I.Potions = v end })
ItemsTab:CreateDropdown({ Name = "Potions", Icon = "list-checks", IconColor = Aozora.Colors.teal, Desc = L("飲むポーション"),
    Options = POTIONS, MultipleOptions = true, CurrentOption = POTION_DEFAULT, Flag = "AutoPotionList",
    Callback = function(list)
        local set = {}
        for _, n in ipairs(type(list) == "table" and list or {}) do set[n] = true end
        I.PotionSet = set
    end })

ItemsTab:CreateSection({ Name = "Pet Treats", Icon = "cookie" })
local feedCard = ItemsTab:CreateParagraph({ Title = "○ off", Content = "-" })
live(1, function()
    local title = (I.Feed and "● auto  ·  " or "○ off  ·  ") .. string.format(L("あげた数 %d"), I.Count.Feed)
    return function() feedCard:Set({ Title = title, Content = L("状況: ") .. I.Status.Feed }) end
end)
ItemsTab:CreateToggle({ Name = "Auto Feed Pets", Icon = "cookie", IconColor = Aozora.Colors.orange,
    Desc = L("付けているペットにお菓子をあげてレベルを上げる"), CurrentValue = false, Flag = "AutoFeedPets",
    Callback = function(v) I.Feed = v end })
if #TREATS > 0 then
    ItemsTab:CreateDropdown({ Name = "Treats", Icon = "list-checks", IconColor = Aozora.Colors.teal, Desc = L("使うお菓子"),
        Options = TREATS, MultipleOptions = true, CurrentOption = TREATS, Flag = "AutoFeedTreats",
        Callback = function(list)
            local set = {}
            for _, n in ipairs(type(list) == "table" and list or {}) do set[n] = true end
            I.FeedSet = set
        end })
end

ItemsTab:CreateSection({ Name = "Gifts & Eggs", Icon = "gift" })
local openCard = ItemsTab:CreateParagraph({ Title = "○ off", Content = "-" })
live(1, function()
    local on = I.Gifts or I.Eggs
    local title = (on and "● auto  ·  " or "○ off  ·  ") .. string.format(L("ギフト %d · 卵 %d"), I.Count.Gifts, I.Count.Eggs)
    local d = data()
    local items = owned(d)
    local have = {}
    for _, name in ipairs(EGGS) do
        if (tonumber(items[name]) or 0) > 0 then table.insert(have, name .. " x" .. formatNumber(items[name])) end
    end
    local content = (#have > 0 and table.concat(have, "\n") .. "\n" or "") .. L("状況: ") .. I.Status.Open
    return function() openCard:Set({ Title = title, Content = content }) end
end)
ItemsTab:CreateToggle({ Name = "Auto Open Gifts", Icon = "gift", IconColor = Aozora.Colors.pink,
    Desc = L("持っているギフトを開ける"), CurrentValue = false, Flag = "AutoOpenGifts",
    Callback = function(v) I.Gifts = v end })
ItemsTab:CreateToggle({ Name = "Auto Open Chronos Eggs", Icon = "egg", IconColor = Aozora.Colors.purple,
    Desc = L("Chronos Egg などの限定の卵を開ける"), CurrentValue = false, Flag = "AutoOpenExclusiveEggs",
    Callback = function(v) I.Eggs = v end })
ItemsTab:CreateDropdown({ Name = "Eggs", Icon = "list-checks", IconColor = Aozora.Colors.teal, Desc = L("開ける卵"),
    Options = EGGS, MultipleOptions = true, CurrentOption = EGGS, Flag = "AutoOpenEggList",
    Callback = function(list)
        local set = {}
        for _, n in ipairs(type(list) == "table" and list or {}) do set[n] = true end
        I.EggSet = set
    end })

ItemsTab:CreateSection({ Name = "Relic & Totems", Icon = "gem" })
local relicCard = ItemsTab:CreateParagraph({ Title = "-", Content = "-" })
live(1, function()
    local d = data()
    local eq = d and type(d.Mastery) == "table" and d.Mastery.EquippedRelic
    local title = "Relic: " .. tostring(eq or "-") .. string.format(L("  ·  置いた Totem %d"), I.Count.Totems)
    local content = "Relic  ·  " .. I.Status.Relic .. "\nTotem  ·  " .. I.Status.Totems
    return function() relicCard:Set({ Title = title, Content = content }) end
end)
ItemsTab:CreateToggle({ Name = "Auto Equip Relic", Icon = "gem", IconColor = Aozora.Colors.yellow,
    Desc = L("選んだ Relic を付けたままにする"), CurrentValue = false, Flag = "AutoEquipRelic",
    Callback = function(v) I.Relic = v end })
ItemsTab:CreateDropdown({ Name = "Relic", Icon = "list", IconColor = Aozora.Colors.teal,
    Desc = L("Best: Holy Grail > Secret > Hatch > Enchant > Tap > Golden"),
    Options = RELIC_NAMES, CurrentOption = "Best", AllowNone = false, Flag = "AutoRelicChoice",
    Callback = function(opt)
        if type(opt) == "table" then opt = opt[1] end
        if type(opt) == "string" then I.RelicChoice = opt end
    end })
ItemsTab:CreateToggle({ Name = "Auto Place Totems", Icon = "landmark", IconColor = Aozora.Colors.green,
    Desc = L("今いる場所 (卵の前) に Totem を置く"), CurrentValue = false, Flag = "AutoPlaceTotems",
    Callback = function(v) I.Totems = v end })
if #TOTEM_NAMES > 0 then
    ItemsTab:CreateDropdown({ Name = "Totems", Icon = "list-checks", IconColor = Aozora.Colors.teal, Desc = L("置く Totem"),
        Options = TOTEM_NAMES, MultipleOptions = true, CurrentOption = TOTEM_DEFAULT, Flag = "AutoTotemList",
        Callback = function(list)
            local set = {}
            for _, n in ipairs(type(list) == "table" and list or {}) do
                if TOTEMS[n] then set[TOTEMS[n]] = true end
            end
            I.TotemSet = set
        end })
end
ItemsTab:CreateCheckbox({ Name = "Only While Hatching", Icon = "egg", IconColor = Aozora.Colors.gray, CurrentValue = true,
    Flag = "TotemHatchOnly", Callback = function(v) I.TotemHatchOnly = v end })

end)

-- ========================================================================
-- Events: Lucky Eggs / 風船・ブタ・雲の雨 / Giveaway / Bouncy Ball License
-- ========================================================================
run(function()
local M = {
    Events = Travel.Module("Shared.Admin.WorldEventConfig"),
    Balloon = Travel.Module("Shared.Admin.BalloonFlight"),
    Pig = Travel.Module("Shared.Admin.PigFlight"),
    LuckyEgg = Travel.Module("Shared.Game.LuckyEggMachineConfig"),
}
local E = {
    LuckyEggs = false, LuckyReturn = true,
    Balloons = false, Pigs = false, Clouds = false, CloudReturn = true,
    Giveaways = false,
    BalloonList = {}, PigList = {}, CloudDone = {}, CloudTries = {},
    Count = { Lucky = 0, Balloons = 0, Pigs = 0, Clouds = 0, Giveaways = 0 },
    Status = { Lucky = "-", World = "-", Giveaway = "-" },
    GiveawayTried = {},
}
local LUCKY = M.LuckyEgg or { Island = "Heaven", Tag = "LuckyEggMachine", CooldownSeconds = 21600, Boost = "Lucky Eggs" }
local BALLOON_RANGE = (M.Events and M.Events.Balloon and M.Events.Balloon.HitRange or 150) - 8
local PIG_RANGE = (M.Events and M.Events.Pig and M.Events.Pig.HitRange or 120) - 8
local CLOUD_TAG = M.Events and M.Events.Cloud and M.Events.Cloud.Tag or "CloudRainPickup"

local function serverNow() return Workspace:GetServerTimeNow() end

-- ---- Lucky Eggs (Heaven の Lucky Egg Machine。6 時間ごと) --------------
local function luckyReadyIn(d)
    local m = d and type(d.Machines) == "table" and d.Machines.LuckyEgg
    local last = type(m) == "table" and tonumber(m.Last) or 0
    return (last or 0) + (LUCKY.CooldownSeconds or 21600) - serverNow()
end
local function luckySpot()
    for _, m in ipairs(CollectionService:GetTagged(LUCKY.Tag or "LuckyEggMachine")) do
        if m:IsDescendantOf(Workspace) and (m:IsA("Model") or m:IsA("BasePart")) then
            return Travel.Beside(m, 6)
        end
    end
    return nil
end
function E.LuckyEgg()
    local d = getPlayerData()
    if not d then return end
    local wait = luckyReadyIn(d)
    if wait > 0 then
        E.Status.Lucky = string.format(L("次まで %s"), Machines.Clock and Machines.Clock(wait) or (math.floor(wait / 60) .. "m"))
        return
    end
    if not Travel.IslandOpen(LUCKY.Island or "Heaven", d) then
        E.Status.Lucky = string.format(L("%s がまだ解放されていません"), tostring(LUCKY.Island or "Heaven"))
        return
    end
    local res, err = Travel.Go(luckySpot, { LUCKY.Island or "Heaven" }, function()
        return Travel.Invoke("LuckyEggMachineService", "Activate")
    end, E.LuckyReturn)
    if type(res) == "table" and res.Success == true then
        E.Count.Lucky = E.Count.Lucky + 1
        E.Status.Lucky = L("Lucky Eggs を起動しました")
        notify({ Title = "Lucky Eggs", Content = L("Lucky Eggs を起動しました"), Type = "Success", Duration = 3 })
    else
        E.Status.Lucky = err and tostring(err) or (type(res) == "table" and tostring(res.Reason) or L("起動できませんでした"))
    end
end

-- ---- 風船 / ブタ (近くを飛んでいる物に Hit を送る) ---------------------
local function listen(service, name, fn)
    local r = Travel.Remote(service, "RE", name)
    if r then track(r.OnClientEvent:Connect(fn)) end
end
local function addBalloon(b)
    if type(b) == "table" and type(b.Uid) == "string" and typeof(b.Origin) == "Vector3" and type(b.LaunchedAt) == "number" then
        E.BalloonList[b.Uid] = { Flight = b, Last = 0 }
    end
end
local function addPig(p)
    if type(p) == "table" and type(p.Uid) == "string" and typeof(p.Centre) == "Vector3" and typeof(p.Pass) == "Vector3" and type(p.LaunchedAt) == "number" then
        E.PigList[p.Uid] = { Flight = p, Last = 0 }
    end
end
listen("BalloonPartyService", "Launched", addBalloon)
listen("BalloonPartyService", "Popped", function(uid) if type(uid) == "string" then E.BalloonList[uid] = nil end end)
listen("PigsCouldFlyService", "Launched", addPig)
listen("PigsCouldFlyService", "Caught", function(uid) if type(uid) == "string" then E.PigList[uid] = nil end end)
listen("PigsCouldFlyService", "Retired", function(uid) if type(uid) == "string" then E.PigList[uid] = nil end end)
listen("CloudRainService", "Collected", function(uid) if type(uid) == "string" then E.CloudDone[uid] = true end end)
function E.Resync(kind)
    if kind == "Balloon" then
        local list = Travel.Invoke("BalloonPartyService", "GetActive")
        for _, b in pairs(type(list) == "table" and list or {}) do addBalloon(b) end
    elseif kind == "Pig" then
        local list = Travel.Invoke("PigsCouldFlyService", "GetActive")
        for _, p in pairs(type(list) == "table" and list or {}) do addPig(p) end
    elseif kind == "Cloud" then
        local list = Travel.Invoke("CloudRainService", "GetCollected")
        for _, uid in pairs(type(list) == "table" and list or {}) do
            if type(uid) == "string" then E.CloudDone[uid] = true end
        end
    end
end
local function hitNearby(list, flightMod, range, cooldown, remote, counterKey)
    local hrp = getHRP()
    if not (hrp and flightMod and remote) then return 0 end
    local now, clock, n = serverNow(), os.clock(), 0
    for uid, b in pairs(list) do
        local t = now - b.Flight.LaunchedAt
        if t >= (flightMod.Lifetime or 40) then
            list[uid] = nil
        elseif clock - b.Last >= cooldown then
            local ok, pos = pcall(flightMod.Position, b.Flight, t)
            if ok and typeof(pos) == "Vector3" and (pos - hrp.Position).Magnitude <= range then
                b.Last = clock
                pcall(remote.FireServer, remote, uid)
                E.Count[counterKey] = E.Count[counterKey] + 1
                n = n + 1
            end
        end
    end
    return n
end

-- ---- 雲の雨 (雲の上のコイン / Gem に触れて拾う) -------------------------
local function cloudPickups()
    local out = {}
    for _, p in ipairs(CollectionService:GetTagged(CLOUD_TAG)) do
        local uid = p:GetAttribute("Uid")
        if p:IsA("BasePart") and p:IsDescendantOf(Workspace) and type(uid) == "string" and not E.CloudDone[uid]
            and (E.CloudTries[uid] or 0) < 2 and not World.BlockedAt(p.Position) then
            table.insert(out, p)
        end
    end
    return out
end
function E.CollectClouds()
    local list = cloudPickups()
    if #list == 0 or Travel.Busy or Defense.Active then return end
    local hrp = getHRP()
    if not hrp then return end
    local home = hrp.CFrame
    Travel.Busy = true
    pcall(function()
        local tried = {}
        for _ = 1, #list do
            if not (E.Clouds and scriptRunning) then break end
            local h = getHRP()
            if not h then break end
            local best, bestD = nil, math.huge
            for _, p in ipairs(cloudPickups()) do
                local d = (p.Position - h.Position).Magnitude
                if not tried[p] and d < bestD then best, bestD = p, d end
            end
            if not best then break end
            tried[best] = true
            local bestUid = best:GetAttribute("Uid")
            if type(bestUid) == "string" then E.CloudTries[bestUid] = (E.CloudTries[bestUid] or 0) + 1 end
            Machines.MoveTo(CFrame.new(best.Position))
            if type(firetouchinterest) == "function" then
                pcall(firetouchinterest, h, best, 0)
                pcall(firetouchinterest, h, best, 1)
            end
            task.wait(0.35)
            local uid = best:GetAttribute("Uid")
            if not best:IsDescendantOf(Workspace) or (type(uid) == "string" and E.CloudDone[uid]) then
                E.Count.Clouds = E.Count.Clouds + 1
            end
        end
    end)
    if E.CloudReturn then
        task.wait(0.2)
        Machines.MoveTo(home)
    end
    Travel.Busy = false
end

-- ---- Giveaway (無料の 1 口で参加) ---------------------------------------
function E.EnterGiveaways()
    if ReplicatedStorage:GetAttribute("TS2GiveawaysOn") ~= true then
        E.Status.Giveaway = L("今はゲーム側で Giveaway がオフです")
        return
    end
    local state = Travel.Invoke("GiveawayService", "GetState")
    local list = type(state) == "table" and state.Giveaways
    if type(list) ~= "table" then E.Status.Giveaway = L("読み込めませんでした") return end
    local d = getPlayerData()
    local entries = d and type(d.Giveaways) == "table" and type(d.Giveaways.Entries) == "table" and d.Giveaways.Entries or {}
    local live, joined = 0, 0
    for _, g in pairs(list) do
        if type(g) == "table" and g.State == "Live" and g.HostUserId ~= LocalPlayer.UserId then
            live = live + 1
            local mine = entries[g.Id] ~= nil
            for _, e in pairs(type(g.Entrants) == "table" and g.Entrants or {}) do
                if type(e) == "table" and e.UserId == LocalPlayer.UserId then mine = true end
            end
            if mine then
                joined = joined + 1
            elseif not E.GiveawayTried[g.Id] then
                E.GiveawayTried[g.Id] = true
                local res = Travel.Invoke("GiveawayService", "Enter", { Id = g.Id, Tickets = 0 })
                if type(res) == "table" and res.Ok == true then
                    joined = joined + 1
                    E.Count.Giveaways = E.Count.Giveaways + 1
                end
                task.wait(1)
            end
        end
    end
    E.Status.Giveaway = string.format(L("開催中 %d · 参加中 %d"), live, joined)
end
listen("GiveawayService", "Changed", function() E.GiveawayDirty = true end)

-- ---- ループ -------------------------------------------------------------
task.spawn(function()
    local last = {}
    local function due(key, every)
        if os.clock() - (last[key] or 0) >= every then last[key] = os.clock() return true end
        return false
    end
    while scriptRunning do
        if E.Balloons then
            if due("bs", 30) then pcall(E.Resync, "Balloon") end
            pcall(hitNearby, E.BalloonList, M.Balloon, BALLOON_RANGE, 0.15, Travel.Remote("BalloonPartyService", "RE", "Hit"), "Balloons")
        end
        if E.Pigs then
            if due("ps", 30) then pcall(E.Resync, "Pig") end
            pcall(hitNearby, E.PigList, M.Pig, PIG_RANGE, 0.55, Travel.Remote("PigsCouldFlyService", "RE", "Hit"), "Pigs")
        end
        if E.Clouds and due("c", 4) then
            if due("cs", 60) then pcall(E.Resync, "Cloud") end
            pcall(E.CollectClouds)
        end
        if E.LuckyEggs and due("l", 30) then pcall(E.LuckyEgg) end
        if E.Giveaways and (due("g", 60) or (E.GiveawayDirty and due("gd", 5))) then
            E.GiveawayDirty = false
            pcall(E.EnterGiveaways)
        end
        task.wait(0.15)
    end
end)

-- ---- UI -----------------------------------------------------------------
local EventsTab = Window:CreateTab({ Name = "Events", Desc = "lucky eggs · balloons · pigs · giveaways", Icon = "party-popper" })

EventsTab:CreateSection({ Name = "Lucky Eggs", Icon = "egg" })
local luckyCard = EventsTab:CreateParagraph({ Title = "○ off", Content = "-" })
live(1, function()
    local d = getPlayerData()
    local active = d and type(d.ActiveBoosts) == "table" and tonumber(d.ActiveBoosts[LUCKY.Boost or "Lucky Eggs"]) or 0
    local wait = d and luckyReadyIn(d) or 0
    local title = (E.LuckyEggs and "● auto" or "○ off") .. "  ·  " .. (active > 0 and string.format(L("効果中 %d:%02d"), math.floor(active / 60), math.floor(active % 60))
        or (wait <= 0 and L("使えます") or string.format(L("あと %s"), Machines.Clock and Machines.Clock(wait) or "-")))
    local content = L("Heaven のマシンで 10 分間 Luck +50% など (6 時間ごと)") .. "\n" .. L("状況: ") .. E.Status.Lucky
    return function() luckyCard:Set({ Title = title, Content = content }) end
end)
EventsTab:CreateToggle({ Name = "Auto Lucky Eggs", Icon = "egg", IconColor = Aozora.Colors.purple,
    Desc = L("使えるようになったらマシンを起動しに行く"), CurrentValue = false, Flag = "AutoLuckyEggs",
    Callback = function(v) E.LuckyEggs = v end })
EventsTab:CreateCheckbox({ Name = "Come Back After", Icon = "undo-2", IconColor = Aozora.Colors.teal, CurrentValue = true,
    Flag = "LuckyEggsReturn", Callback = function(v) E.LuckyReturn = v end })

EventsTab:CreateSection({ Name = "World Events", Icon = "sparkles" })
local worldCard = EventsTab:CreateParagraph({ Title = "-", Content = "-" })
live(1, function()
    local b, p, c = 0, 0, #cloudPickups()
    for _ in pairs(E.BalloonList) do b = b + 1 end
    for _ in pairs(E.PigList) do p = p + 1 end
    local title = string.format(L("風船 %d · ブタ %d · 雲の雨 %d"), b, p, c)
    local content = string.format(L("当てた回数  ·  風船 %d · ブタ %d · 雲 %d 個"), E.Count.Balloons, E.Count.Pigs, E.Count.Clouds)
        .. "\n" .. L("イベント中だけ動きます (Admin イベントなど)")
    return function() worldCard:Set({ Title = title, Content = content }) end
end)
EventsTab:CreateToggle({ Name = "Auto Pop Balloons", Icon = "circle-dot", IconColor = Aozora.Colors.red,
    Desc = L("近くの風船を割る"), CurrentValue = false, Flag = "AutoPopBalloons",
    Callback = function(v) E.Balloons = v if v then task.spawn(E.Resync, "Balloon") end end })
EventsTab:CreateToggle({ Name = "Auto Catch Pigs", Icon = "piggy-bank", IconColor = Aozora.Colors.pink,
    Desc = L("近くを飛ぶブタを捕まえる"), CurrentValue = false, Flag = "AutoCatchPigs",
    Callback = function(v) E.Pigs = v if v then task.spawn(E.Resync, "Pig") end end })
EventsTab:CreateToggle({ Name = "Auto Cloud Rain", Icon = "cloud-rain", IconColor = Aozora.Colors.blue,
    Desc = L("雲の上のコインと Gem を拾いに行く"), CurrentValue = false, Flag = "AutoCloudRain",
    Callback = function(v) E.Clouds = v if v then task.spawn(E.Resync, "Cloud") end end })
EventsTab:CreateCheckbox({ Name = "Come Back After", Icon = "undo-2", IconColor = Aozora.Colors.teal, CurrentValue = true,
    Flag = "CloudRainReturn", Callback = function(v) E.CloudReturn = v end })

EventsTab:CreateSection({ Name = "Giveaways", Icon = "ticket" })
local gaCard = EventsTab:CreateParagraph({ Title = "○ off", Content = "-" })
live(1, function()
    local title = (E.Giveaways and "● auto  ·  " or "○ off  ·  ") .. string.format(L("参加した数 %d"), E.Count.Giveaways)
    return function() gaCard:Set({ Title = title, Content = L("状況: ") .. E.Status.Giveaway }) end
end)
EventsTab:CreateToggle({ Name = "Auto Enter Giveaways", Icon = "ticket", IconColor = Aozora.Colors.green,
    Desc = L("開催中の Giveaway に無料で参加 (チケットは使わない)"), CurrentValue = false, Flag = "AutoEnterGiveaways",
    Callback = function(v) E.Giveaways = v if v then E.GiveawayTried = {} E.GiveawayDirty = true end end })

-- ---- Bouncy Ball License ------------------------------------------------
-- ゲームの流れ (BouncyObbyController):
--   Autumn の Invisible Toilet に Slime 20 個 → CraftKey で Bouncy Key → Enter でコースへ
--   → 各チェックポイント (CheckpointIndex) で Reach{Index} → ゴール (Finish) で Finish (開始から 45 秒以上)
-- Slime は Mushroom の Glow Mushroom (動く敵) を壊すと 4 個出る (8 分ごと)。足りない時は Auto Break を一時的に借りて集める
-- Boingo のクエスト (話す / Bounce Core 5 個) は License とは別に、できる所だけ進める
local BB = {
    On = false, FarmSlime = true, Next = 0, Status = "-", Borrowed = nil,
    Line = nil, Cfg = nil, NpcCfg = nil, BoingoNext = 0,
}
BB.NpcCfg = Travel.Module("Shared.Quests.NpcQuestConfig")
BB.Cfg = Travel.Module("Shared.Game.BouncyObbyConfig")
BB.Line = BB.NpcCfg and BB.NpcCfg.Lines and BB.NpcCfg.Lines.BouncyBall
local OBBY = BB.Cfg or {}
local KEY_ITEM, KEY_COST = OBBY.KeyItem or "Slime", OBBY.KeyCost or 20
local MIN_FINISH = (OBBY.MinFinishSeconds or 45) + 4

local function bbData() return getPlayerData() end
local function bbProgress(d)
    if BB.Cfg and BB.Cfg.GetProgress then
        local ok, p = pcall(BB.Cfg.GetProgress, d)
        if ok and type(p) == "table" then return p end
    end
    local o = d and type(d.BouncyObby) == "table" and d.BouncyObby or {}
    return { Key = o.Key == true, Checkpoint = tonumber(o.Checkpoint) or 0, Reached = tonumber(o.Reached) or 0 }
end
local function bbLicensed(d)
    return d and type(d.Unlocks) == "table" and d.Unlocks.BouncyBallLicense == true
end
local function bbSlime(d)
    local items = d and type(d.Items) == "table" and type(d.Items.Owned) == "table" and d.Items.Owned or {}
    return tonumber(items[KEY_ITEM]) or 0
end
local function bbActive() return LocalPlayer:GetAttribute("BouncyObbyActive") == true end
local function bbCall(name, arg) return Travel.Invoke("BouncyObbyService", name, arg) end
local function npcSpot(id)
    return function()
        local npc = Travel.Interactable(id)
        return npc and Travel.Beside(npc, 4) or nil
    end
end

-- Slime 集め: Auto Break を「動く敵だけ / Mushroom だけ」にして借りる (終わったら元に戻す)
local function borrowBreak()
    if BB.Borrowed then return end
    BB.Borrowed = {
        BreakEnabled = Chest.BreakEnabled, IslandHopper = Chest.IslandHopper, TargetMode = Chest.TargetMode,
        MobIslands = Chest.MobIslands, SkipCooldownMobs = Chest.SkipCooldownMobs,
    }
    local only = {}
    for _, mob in pairs(Chest.MobTypes or {}) do
        if type(mob) == "table" and mob.Island then only[mob.Island] = mob.Island == "Mushroom" end
    end
    only.Mushroom = true
    Chest.MobIslands = only
    Chest.TargetMode = "Mobs Only"
    Chest.SkipCooldownMobs = true
    Chest.IslandHopper = true
    Chest.BreakEnabled = true
end
local function returnBreak()
    local b = BB.Borrowed
    if not b then return end
    BB.Borrowed = nil
    Chest.BreakEnabled = b.BreakEnabled
    Chest.IslandHopper = b.IslandHopper
    Chest.TargetMode = b.TargetMode
    Chest.MobIslands = b.MobIslands
    Chest.SkipCooldownMobs = b.SkipCooldownMobs
end

-- Boingo のクエスト (できる所だけ。License の邪魔はしない)
local function bbBoingo(d)
    local line = BB.Line
    if not line or os.clock() < BB.BoingoNext then return end
    BB.BoingoNext = os.clock() + 60
    local available = true
    if BB.NpcCfg and BB.NpcCfg.IsAvailable then
        local ok, v = pcall(BB.NpcCfg.IsAvailable, d)
        available = not ok or v == true
    end
    if not available then return end
    local entry = type(d.NpcQuests) == "table" and d.NpcQuests[line.Id] or nil
    if type(entry) == "table" and entry.Done == true then return end
    local step = type(entry) == "table" and line.Steps[entry.Step] or nil
    if entry == nil or (step and step.Kind == "Talk") then
        Travel.Go(npcSpot(line.Npc), { "Spawn" }, function()
            return Travel.Invoke("NpcQuestService", "Talk", { Line = line.Id })
        end, true)
    elseif step and step.Kind == "Collect" then
        local found = type(entry.Found) == "table" and entry.Found or {}
        Travel.Go(function() local h = getHRP() return h and h.CFrame end, nil, function()
            for _, core in ipairs(line.Cores or {}) do
                if not found[core.Id] and BB.On then
                    Machines.MoveTo(CFrame.new(core.Position + Vector3.new(0, 3, 0)))
                    task.wait(0.7)
                    Travel.Invoke("NpcQuestService", "Collect", { Line = line.Id, Core = core.Id })
                    task.wait(0.3)
                end
            end
        end, true)
    end
end

-- コースの Part を探す。読み込まれていなければ、前のチェックポイントの先 (進む向き) を読み込んで待つ
local function obbyModel() return Workspace:FindFirstChild(OBBY.ModelName or "BouncyObby") end
local function streamAhead(from, dir)
    local points = { from }
    if dir then
        for k = 1, 6 do table.insert(points, from + dir * (70 * k)) end
    end
    local model = obbyModel()
    if model then pcall(function() table.insert(points, model:GetPivot().Position) end) end
    for _, p in ipairs(points) do
        pcall(function() LocalPlayer:RequestStreamAroundAsync(p, 1) end)
    end
end
local function findCourse(test, waitSec, from, dir)
    local deadline = os.clock() + (waitSec or 8)
    repeat
        local model = obbyModel()
        if model then
            for _, p in ipairs(model:GetDescendants()) do
                if p:IsA("BasePart") and test(p) then return p end
            end
        end
        local hrp = getHRP()
        local origin = from or (hrp and hrp.Position)
        if origin then streamAhead(origin, dir) end
        task.wait(0.3)
    until os.clock() > deadline
    return nil
end
-- 床の上に立って、sec 秒そこにとどまる (ゲームに戻された・落ちた時は乗り直す)
local function holdOn(part, sec)
    local target = Travel.OnTop(part)
    local t0 = os.clock()
    repeat
        local hrp = getHRP()
        if hrp and (hrp.Position - target.Position).Magnitude > 6 then Machines.MoveTo(target) end
        hrp = getHRP()
        if hrp then hrp.AssemblyLinearVelocity = Vector3.zero end
        task.wait(0.1)
    until os.clock() - t0 >= sec
end

-- コースの最中は、ゲームの「障害物に当たったらチェックポイントに戻す」(Respawn) を止める
-- (自動で進めている途中に戻されると、チェックポイントを受け付けてもらえなくなるため)
BB.Running = false
local function hookRespawn()
    if BB.Hooked or type(hookmetamethod) ~= "function" or type(getnamecallmethod) ~= "function" then return end
    local rf = Travel.Remote("BouncyObbyService", "RF", "Respawn")
    if not rf then return end
    BB.Hooked = true
    local wrap = type(newcclosure) == "function" and newcclosure or function(fn) return fn end
    local old
    old = hookmetamethod(game, "__namecall", wrap(function(self, ...)
        if BB.Running and scriptRunning and self == rf and getnamecallmethod() == "InvokeServer" then
            return { Success = false, Reason = "Paused" }
        end
        return old(self, ...)
    end))
end

local function bbEnter()
    local r = bbCall("Enter")
    if not (type(r) == "table" and r.Success == true) then
        return false, (type(r) == "table" and r.Reason == "NoKey") and L("鍵がありません") or (L("コースに入れませんでした: ") .. tostring(type(r) == "table" and r.Reason or "-"))
    end
    local t0 = os.clock()
    repeat task.wait(0.3) until bbActive() or os.clock() - t0 > 10
    if not bbActive() then return false, L("コースに入れませんでした") end
    task.wait(1)
    return true
end

-- コースを最後まで進める。成功で true
local function bbRunCourse()
    hookRespawn()
    if not bbActive() then
        local ok, err = bbEnter()
        if not ok then return nil, err end
    end
    BB.Running = true
    local runStart = LocalPlayer:GetAttribute("BouncyObbyRunStart")
    runStart = type(runStart) == "number" and runStart or Workspace:GetServerTimeNow()
    local total = tonumber(Workspace:GetAttribute("BouncyObbyCheckpoints")) or 0
    if total <= 0 then
        task.wait(2)
        total = tonumber(Workspace:GetAttribute("BouncyObbyCheckpoints")) or 0
    end
    local reEnter = 0
    local lastPos, lastDir = nil, nil
    -- チェックポイントを 1 つずつ。サーバーが受け付けたか確かめて次へ
    local idx = bbProgress(bbData()).Reached + 1
    local tries = 0
    while idx <= total do
        if not (BB.On and scriptRunning) then return nil, L("止めました") end
        if not bbActive() then
            -- コースから出された時は入り直す (保存したチェックポイントから続く)
            reEnter = reEnter + 1
            if reEnter > 3 then return nil, L("コースから出されてしまいます") end
            local ok, err = bbEnter()
            if not ok then return nil, err end
            idx = bbProgress(bbData()).Reached + 1
        end
        BB.Status = string.format(L("コース: チェックポイント %d / %d"), idx, total)
        local part = findCourse(function(p) return p:GetAttribute("CheckpointIndex") == idx end, 12, lastPos, lastDir)
        if not part then return nil, string.format(L("チェックポイント %d が見つかりません"), idx) end
        holdOn(part, 0.6)
        local r = bbCall("Reach", { Index = idx })
        local t0 = os.clock()
        while bbProgress(bbData()).Reached < idx and not (type(r) == "table" and r.Success == true) and os.clock() - t0 < 2.5 do
            holdOn(part, 0.2)
        end
        local reached = bbProgress(bbData()).Reached
        if (type(r) == "table" and r.Success == true) or reached >= idx then
            if lastPos then
                local d = part.Position - lastPos
                if d.Magnitude > 1 then lastDir = d.Unit end
            end
            lastPos = part.Position
            idx = math.max(idx, reached) + 1
            tries = 0
        elseif reached + 1 < idx then
            -- 前のチェックポイントが抜けている時は、そこからやり直す
            idx = reached + 1
        else
            tries = tries + 1
            if tries >= 4 then
                return nil, string.format(L("チェックポイント %d を受け付けてもらえません (%s)"), idx, tostring(type(r) == "table" and r.Reason or "-"))
            end
            task.wait(0.5)
        end
    end
    -- ゴール (速すぎると TooFast で弾かれるので、開始から 45 秒以上たってから乗る)
    local finish = findCourse(function(p) return p:GetAttribute("Finish") == true end, 15, lastPos, lastDir)
    if not finish then return nil, L("ゴールが見つかりません") end
    for attempt = 1, 4 do
        local left = runStart + MIN_FINISH - Workspace:GetServerTimeNow()
        while left > 0 and BB.On and scriptRunning do
            BB.Status = string.format(L("ゴール前で待機中 (%d 秒)"), math.ceil(left))
            task.wait(math.min(left, 1))
            left = runStart + MIN_FINISH - Workspace:GetServerTimeNow()
        end
        if not (BB.On and scriptRunning) then return nil, L("止めました") end
        if not bbActive() then
            local ok, err = bbEnter()
            if not ok then return nil, err end
        end
        holdOn(finish, 0.8)
        local f = bbCall("Finish")
        if (type(f) == "table" and f.Success == true) or bbLicensed(bbData()) then return true end
        task.wait(1)
        if bbLicensed(bbData()) then return true end
        local reason = type(f) == "table" and tostring(f.Reason) or "-"
        if reason == "TooFast" then
            runStart = runStart + 8
        elseif reason == "MissedCheckpoints" and attempt < 4 then
            -- 抜けているチェックポイントを取り直してから、もう一度ゴールへ
            local missing = bbProgress(bbData()).Reached + 1
            for i = missing, total do
                local p = findCourse(function(x) return x:GetAttribute("CheckpointIndex") == i end, 8)
                if p then
                    holdOn(p, 0.6)
                    bbCall("Reach", { Index = i })
                    holdOn(p, 0.4)
                end
            end
        else
            return nil, L("ゴールできませんでした: ") .. reason
        end
    end
    return nil, L("ゴールできませんでした")
end
-- 1 回分の判断 (鍵 → コース)
function BB.Step()
    local d = bbData()
    if not d then return end
    if bbLicensed(d) then
        returnBreak()
        BB.Status = L("Bouncy Ball License を持っています")
        return true
    end
    pcall(bbBoingo, d)
    d = bbData() or d
    local progress = bbProgress(d)
    local needKey = not progress.Key and not bbActive()
    if needKey and bbSlime(d) < KEY_COST then
        if BB.FarmSlime and Travel.IslandOpen("Mushroom", d) then
            borrowBreak()
            BB.Status = string.format(L("Slime 集め中 %d / %d (Mushroom の Glow Mushroom を Auto Break で壊しています)"), bbSlime(d), KEY_COST)
        else
            returnBreak()
            BB.Status = string.format(L("Slime %d / %d (Mushroom の Glow Mushroom を壊すと 4 個出ます)"), bbSlime(d), KEY_COST)
        end
        return
    end
    returnBreak()
    if Travel.Busy then BB.Status = L("ほかの機能が移動中") return end
    local res, err
    if bbActive() then
        -- もうコースの中にいる (前の続き)
        Travel.Busy = true
        local ok, a, b = pcall(bbRunCourse)
        Travel.Busy = false
        res, err = ok and a or nil, ok and b or tostring(a)
    else
        BB.Status = needKey and L("Invisible Toilet で鍵を作りに行きます") or L("Invisible Toilet へ行きます")
        res, err = Travel.Go(npcSpot(OBBY.NpcId or "InvisibleToilet"), { "Autumn" }, function()
            if needKey then
                local k = bbCall("CraftKey")
                if not (type(k) == "table" and (k.Success == true or k.Reason == "AlreadyOwned")) then
                    return nil, L("鍵を作れませんでした: ") .. tostring(type(k) == "table" and k.Reason or "-")
                end
                task.wait(0.6)
            end
            return bbRunCourse()
        end, true)
    end
    BB.Running = false
    if bbActive() then pcall(bbCall, "Leave") end
    if res == true or bbLicensed(bbData()) then
        BB.Status = L("Bouncy Ball License を手に入れました")
        notify({ Title = "Bouncy Ball", Content = L("Bouncy Ball License を手に入れました"), Type = "Success", Duration = 5 })
        return true
    end
    BB.Status = tostring(err or L("失敗しました"))
end

task.spawn(function()
    while scriptRunning do
        if BB.On and os.clock() >= BB.Next then
            BB.Next = os.clock() + 10
            local ok, done = pcall(BB.Step)
            if not ok then BB.Status = tostring(done) end
            if ok and done == true then BB.Next = os.clock() + 300 end
        elseif not BB.On and BB.Borrowed then
            returnBreak()
        end
        task.wait(1)
    end
end)

EventsTab:CreateSection({ Name = "Bouncy Ball License", Icon = "circle" })
local bbCard = EventsTab:CreateParagraph({ Title = "○ off", Content = "-" })
live(1, function()
    local d = bbData()
    local p = d and bbProgress(d) or { Key = false, Reached = 0 }
    local title = bbLicensed(d) and L("● 持っています") or ((BB.On and "● auto" or "○ off") .. string.format(L("  ·  Slime %d / %d  ·  鍵 %s"),
        bbSlime(d), KEY_COST, p.Key and "✓" or "-"))
    local content = L("Slime 20 個で鍵 → コースを最後まで (Boingo のクエストも進めます)") .. "\n" .. L("状況: ") .. tostring(BB.Status)
    return function() bbCard:Set({ Title = title, Content = content }) end
end)
EventsTab:CreateToggle({ Name = "Auto Bouncy Ball License", Icon = "circle", IconColor = Aozora.Colors.blue,
    Desc = L("鍵作りからゴールまで自動"), CurrentValue = false, Flag = "AutoBouncyLicense",
    Callback = function(v)
        BB.On = v
        BB.Next = 0
        BB.BoingoNext = 0
        if not v then returnBreak() end
    end })
EventsTab:CreateCheckbox({ Name = "Farm Slime", Icon = "droplet", IconColor = Aozora.Colors.green, CurrentValue = true,
    Flag = "BouncyFarmSlime", Desc = L("足りない時は Auto Break で Glow Mushroom を壊して集める"),
    Callback = function(v) BB.FarmSlime = v if not v then returnBreak() end end })
end)

-- ========================================================================
-- Player: 移動 (速さ / ジャンプ / 飛行 / 無限ジャンプ / 壁抜け) / 軽くする / サーバー
-- ========================================================================
run(function()
local TeleportService = game:GetService("TeleportService")
local GuiService = game:GetService("GuiService")
local UserInputService = game:GetService("UserInputService")
local P = {
    Speed = false, SpeedValue = 32, Jump = false, JumpValue = 75,
    Fly = false, FlySpeed = 60, InfJump = false, Noclip = false,
    FpsCap = false, FpsValue = 60, No3D = false,
    Reconnect = false, Hopping = false,
    Saved = nil, Movers = nil, NoclipWas = nil,
}

local function humanoid()
    local char = LocalPlayer.Character
    return char and char:FindFirstChildOfClass("Humanoid") or nil
end
-- 最初に触る前の値を覚えておく (OFF にした時に戻す)
local function remember(hum)
    if P.Saved and P.Saved.Hum == hum then return end
    P.Saved = { Hum = hum, WalkSpeed = hum.WalkSpeed, JumpPower = hum.JumpPower, UseJumpPower = hum.UseJumpPower, JumpHeight = hum.JumpHeight }
end
local function restoreHumanoid(what)
    local hum = humanoid()
    local s = P.Saved
    if not (hum and s and s.Hum == hum) then return end
    if what == "Speed" then hum.WalkSpeed = s.WalkSpeed end
    if what == "Jump" then
        hum.UseJumpPower = s.UseJumpPower
        hum.JumpPower = s.JumpPower
        hum.JumpHeight = s.JumpHeight
    end
end

-- ---- 飛行 (カメラの向きに進む。Space で上、Ctrl / Q で下) --------------
local function stopFly()
    if P.Movers then
        for _, m in pairs(P.Movers) do pcall(function() m:Destroy() end) end
        P.Movers = nil
    end
    local hum = humanoid()
    if hum then hum.PlatformStand = false end
end
local function stepFly()
    local hrp, hum = getHRP(), humanoid()
    if not (hrp and hum) then return end
    if not (P.Movers and P.Movers.Vel and P.Movers.Vel.Parent == hrp) then
        stopFly()
        local vel = Instance.new("BodyVelocity")
        vel.Name = "LarphubFly"
        vel.MaxForce = Vector3.new(1e9, 1e9, 1e9)
        vel.Velocity = Vector3.zero
        vel.Parent = hrp
        local gyro = Instance.new("BodyGyro")
        gyro.Name = "LarphubFlyGyro"
        gyro.MaxTorque = Vector3.new(1e9, 1e9, 1e9)
        gyro.P = 9e4
        gyro.CFrame = hrp.CFrame
        gyro.Parent = hrp
        P.Movers = { Vel = vel, Gyro = gyro }
    end
    hum.PlatformStand = true
    local cam = Workspace.CurrentCamera
    local look = cam and cam.CFrame.LookVector or Vector3.new(0, 0, -1)
    local right = cam and cam.CFrame.RightVector or Vector3.new(1, 0, 0)
    local flatLook = Vector3.new(look.X, 0, look.Z)
    local flatRight = Vector3.new(right.X, 0, right.Z)
    flatLook = flatLook.Magnitude > 0.01 and flatLook.Unit or Vector3.new(0, 0, -1)
    flatRight = flatRight.Magnitude > 0.01 and flatRight.Unit or Vector3.new(1, 0, 0)
    local move = hum.MoveDirection
    local dir = look * move:Dot(flatLook) + flatRight * move:Dot(flatRight)
    if UserInputService:IsKeyDown(Enum.KeyCode.Space) then dir = dir + Vector3.new(0, 1, 0) end
    if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) or UserInputService:IsKeyDown(Enum.KeyCode.Q) then dir = dir - Vector3.new(0, 1, 0) end
    P.Movers.Vel.Velocity = dir.Magnitude > 0.01 and dir.Unit * P.FlySpeed or Vector3.zero
    P.Movers.Gyro.CFrame = CFrame.new(hrp.Position, hrp.Position + flatLook)
end

-- ---- 壁抜け -------------------------------------------------------------
local function stepNoclip()
    local char = LocalPlayer.Character
    if not char then return end
    for _, p in ipairs(char:GetDescendants()) do
        if p:IsA("BasePart") and p.CanCollide then
            if p.Name == "HumanoidRootPart" and P.NoclipWas == nil then P.NoclipWas = true end
            p.CanCollide = false
        end
    end
end
local function stopNoclip()
    restoreCharacterCollisions()
    local hrp = getHRP()
    if hrp and P.NoclipWas then hrp.CanCollide = true end
    P.NoclipWas = nil
end

track(RunService.Stepped:Connect(function()
    if P.Noclip then pcall(stepNoclip) end
end))
track(RunService.Heartbeat:Connect(function()
    local hum = humanoid()
    if hum then
        if P.Speed then
            remember(hum)
            if hum.WalkSpeed ~= P.SpeedValue then hum.WalkSpeed = P.SpeedValue end
        end
        if P.Jump then
            remember(hum)
            hum.UseJumpPower = true
            if hum.JumpPower ~= P.JumpValue then hum.JumpPower = P.JumpValue end
        end
    end
    if P.Fly then pcall(stepFly) end
end))
track(UserInputService.JumpRequest:Connect(function()
    if not P.InfJump then return end
    local hum = humanoid()
    if hum and hum:GetState() ~= Enum.HumanoidStateType.Dead then
        hum:ChangeState(Enum.HumanoidStateType.Jumping)
    end
end))
track(LocalPlayer.CharacterAdded:Connect(function()
    P.Movers = nil
    P.Saved = nil
    P.NoclipWas = nil
end))

-- ---- 軽くする -----------------------------------------------------------
local function applyFps()
    if type(setfpscap) ~= "function" then return false end
    pcall(setfpscap, P.FpsCap and P.FpsValue or 0)
    return true
end
local function apply3D()
    pcall(function() RunService:Set3dRenderingEnabled(not P.No3D) end)
end

-- ---- サーバー -----------------------------------------------------------
local function teleportFailed(err)
    P.Hopping = false
    notify({ Title = "Server", Content = L("移動できませんでした: ") .. tostring(err), Type = "Warning", Duration = 4 })
end
local function rejoin()
    if #Players:GetPlayers() <= 1 then
        TeleportService:Teleport(game.PlaceId, LocalPlayer)
    else
        TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LocalPlayer)
    end
end
-- 空きのある別のサーバーへ (人が少ない順に最大 3 ページ探す)
local function serverHop(fewest)
    if P.Hopping then return end
    P.Hopping = true
    notify({ Title = "Server Hop", Content = L("サーバーを探しています..."), Type = "Info", Duration = 3 })
    local found, cursor = {}, nil
    for _ = 1, 3 do
        local url = string.format("https://games.roblox.com/v1/games/%d/servers/Public?sortOrder=%s&limit=100%s",
            game.PlaceId, fewest and "Asc" or "Desc", cursor and ("&cursor=" .. cursor) or "")
        local ok, body = pcall(function() return game:HttpGet(url) end)
        if not ok then break end
        local ok2, res = pcall(function() return HttpService:JSONDecode(body) end)
        if not (ok2 and type(res) == "table" and type(res.data) == "table") then break end
        for _, s in ipairs(res.data) do
            if type(s) == "table" and s.id ~= game.JobId and tonumber(s.playing) and tonumber(s.maxPlayers) and s.playing < s.maxPlayers - 1 then
                table.insert(found, s.id)
            end
        end
        cursor = res.nextPageCursor
        if #found >= 10 or not cursor then break end
    end
    if #found == 0 then
        P.Hopping = false
        notify({ Title = "Server Hop", Content = L("空いているサーバーが見つかりません"), Type = "Warning", Duration = 4 })
        return
    end
    local pick = fewest and found[1] or found[math.random(1, #found)]
    local ok, err = pcall(function() TeleportService:TeleportToPlaceInstance(game.PlaceId, pick, LocalPlayer) end)
    if not ok then teleportFailed(err) end
end
track(TeleportService.TeleportInitFailed:Connect(function(player, _, msg)
    if player == LocalPlayer then teleportFailed(msg) end
end))
-- Auto Reconnect: 切断の画面が出たら同じゲームに入り直す
local lastReconnect = 0
local function reconnect()
    if not P.Reconnect or os.clock() - lastReconnect < 15 then return end
    lastReconnect = os.clock()
    task.wait(2)
    pcall(function() TeleportService:Teleport(game.PlaceId, LocalPlayer) end)
end
track(GuiService.ErrorMessageChanged:Connect(function()
    local ok, msg = pcall(function() return GuiService:GetErrorMessage() end)
    if ok and type(msg) == "string" and msg ~= "" then task.spawn(reconnect) end
end))
pcall(function()
    local overlay = game:GetService("CoreGui"):FindFirstChild("RobloxPromptGui")
    overlay = overlay and overlay:FindFirstChild("promptOverlay")
    if overlay then
        track(overlay.ChildAdded:Connect(function(child)
            if child.Name == "ErrorPrompt" then task.spawn(reconnect) end
        end))
    end
end)

-- スクリプトを止めた時に元に戻す (画面が黒いまま・速いままにならないように)
if getgenv then
    local prev = getgenv().LarphubCleanup
    getgenv().LarphubCleanup = function()
        pcall(function()
            if P.Speed then restoreHumanoid("Speed") end
            if P.Jump then restoreHumanoid("Jump") end
            P.Speed, P.Jump, P.InfJump = false, false, false
            P.Fly = false
            stopFly()
            if P.Noclip then P.Noclip = false stopNoclip() end
            if P.No3D then P.No3D = false apply3D() end
        end)
        if prev then prev() end
    end
end

-- ---- UI -----------------------------------------------------------------
local PlayerTab = Window:CreateTab({ Name = "Player", Desc = "movement · performance · server", Icon = "user" })

PlayerTab:CreateSection({ Name = "Movement", Icon = "footprints" })
PlayerTab:CreateToggle({ Name = "Walk Speed", Icon = "footprints", IconColor = Aozora.Colors.green, CurrentValue = false, Flag = "PlayerSpeedOn",
    Desc = L("歩く速さを変える"), Callback = function(v) P.Speed = v if not v then restoreHumanoid("Speed") end end })
PlayerTab:CreateSlider({ Name = "Speed", Icon = "gauge", IconColor = Aozora.Colors.gray, Range = { 16, 200 }, Increment = 1, Suffix = "",
    CurrentValue = 32, Flag = "PlayerSpeedValue", DependsOn = "PlayerSpeedOn", Callback = function(v) P.SpeedValue = tonumber(v) or 32 end })
PlayerTab:CreateToggle({ Name = "Jump Power", Icon = "arrow-up-from-line", IconColor = Aozora.Colors.blue, CurrentValue = false, Flag = "PlayerJumpOn",
    Desc = L("ジャンプの高さを変える"), Callback = function(v) P.Jump = v if not v then restoreHumanoid("Jump") end end })
PlayerTab:CreateSlider({ Name = "Power", Icon = "gauge", IconColor = Aozora.Colors.gray, Range = { 50, 300 }, Increment = 5, Suffix = "",
    CurrentValue = 75, Flag = "PlayerJumpValue", DependsOn = "PlayerJumpOn", Callback = function(v) P.JumpValue = tonumber(v) or 75 end })
PlayerTab:CreateToggle({ Name = "Fly", Icon = "plane", IconColor = Aozora.Colors.teal, CurrentValue = false, Flag = "PlayerFly",
    Desc = L("カメラの向きに飛ぶ (Space で上 / Ctrl・Q で下)"), Callback = function(v) P.Fly = v if not v then stopFly() end end })
PlayerTab:CreateSlider({ Name = "Fly Speed", Icon = "gauge", IconColor = Aozora.Colors.gray, Range = { 10, 300 }, Increment = 5, Suffix = "",
    CurrentValue = 60, Flag = "PlayerFlySpeed", DependsOn = "PlayerFly", Callback = function(v) P.FlySpeed = tonumber(v) or 60 end })
PlayerTab:CreateToggle({ Name = "Infinite Jump", Icon = "chevrons-up", IconColor = Aozora.Colors.purple, CurrentValue = false, Flag = "PlayerInfJump",
    Desc = L("空中でも何度でもジャンプ"), Callback = function(v) P.InfJump = v end })
PlayerTab:CreateToggle({ Name = "NoClip", Icon = "ghost", IconColor = Aozora.Colors.gray, CurrentValue = false, Flag = "PlayerNoclip",
    Desc = L("壁をすり抜ける"), Callback = function(v) P.Noclip = v if not v then stopNoclip() end end })

PlayerTab:CreateSection({ Name = "Performance", Icon = "cpu" })
PlayerTab:CreateToggle({ Name = "FPS Cap", Icon = "monitor", IconColor = Aozora.Colors.orange, CurrentValue = false, Flag = "PlayerFpsCap",
    Desc = L("FPS の上限を決める (OFF で上限なし)"),
    Callback = function(v)
        P.FpsCap = v
        if not applyFps() and v then
            notify({ Title = "FPS Cap", Content = L("この実行環境では使えません (setfpscap が無い)"), Type = "Warning", Duration = 4 })
        end
    end })
PlayerTab:CreateSlider({ Name = "Max FPS", Icon = "gauge", IconColor = Aozora.Colors.gray, Range = { 5, 360 }, Increment = 5, Suffix = "",
    CurrentValue = 60, Flag = "PlayerFpsValue", DependsOn = "PlayerFpsCap", Callback = function(v) P.FpsValue = tonumber(v) or 60 applyFps() end })
PlayerTab:CreateToggle({ Name = "Disable 3D Rendering", Icon = "eye-off", IconColor = Aozora.Colors.red, CurrentValue = false, Flag = "PlayerNo3D",
    Desc = L("画面の 3D を描かない (放置で軽くなる)"), Callback = function(v) P.No3D = v apply3D() end })

PlayerTab:CreateSection({ Name = "Server", Icon = "server" })
local serverCard = PlayerTab:CreateParagraph({ Title = "-", Content = "-" })
live(2, function()
    local title = string.format(L("プレイヤー %d / %d"), #Players:GetPlayers(), Players.MaxPlayers)
    local content = "Job ID: " .. tostring(game.JobId ~= "" and game.JobId or "-")
    return function() serverCard:Set({ Title = title, Content = content }) end
end)
PlayerTab:CreateToggle({ Name = "Anti AFK", Icon = "coffee", IconColor = Aozora.Colors.brown, CurrentValue = true, Flag = "PlayerAntiAfk",
    Desc = L("放置で切断されないようにする"), Callback = function(v) Travel.AntiAfk = v end })
PlayerTab:CreateToggle({ Name = "Auto Reconnect", Icon = "refresh-cw", IconColor = Aozora.Colors.green, CurrentValue = false, Flag = "PlayerReconnect",
    Desc = L("切断されたら入り直す"), Callback = function(v) P.Reconnect = v end })
PlayerTab:CreateButton({ Name = "Server Hop", Icon = "shuffle", IconColor = Aozora.Colors.blue, Desc = L("別のサーバーへ移る"),
    Callback = function() task.spawn(serverHop, false) end })
PlayerTab:CreateButton({ Name = "Small Server", Icon = "users", IconColor = Aozora.Colors.teal, Desc = L("人が少ないサーバーへ移る"),
    Callback = function() task.spawn(serverHop, true) end })
PlayerTab:CreateButton({ Name = "Rejoin Server", Icon = "rotate-ccw", IconColor = Aozora.Colors.orange, Desc = L("今のサーバーに入り直す"),
    Callback = function()
        local ok, err = pcall(rejoin)
        if not ok then teleportFailed(err) end
    end })
PlayerTab:CreateButton({ Name = "Copy Job ID", Icon = "copy", IconColor = Aozora.Colors.gray, Desc = L("サーバーの ID をコピー"),
    Callback = function()
        if type(setclipboard) == "function" then
            pcall(setclipboard, game.JobId)
            notify({ Title = "Job ID", Content = L("コピーしました"), Type = "Success", Duration = 2 })
        else
            notify({ Title = "Job ID", Content = game.JobId, Type = "Info", Duration = 8 })
        end
    end })
end)

-- ========================================================================
-- Extras: コード / 称号
-- ========================================================================
run(function()
local ExtraTab = Window:CreateTab({ Name = "Extras", Desc = "codes · titles", Icon = "ticket" })

-- ---- Codes -------------------------------------------------------------
-- 入力したコードは Larphub/codes_<UserId>.json に覚えて、次からは送らない
local Codes = {
    List = { "30MVISITS", "HEAVEN", "spooky", "BOO!" }, -- 2026-11-08 時点で使えるコード
    URL = "https://larphub.ryotogucci.workers.dev/codes?k=ILOVELARPSSSSSS", -- 1 行に 1 つ。置いてあれば上に足す
    File = "Larphub/codes_" .. tostring(LocalPlayer.UserId) .. ".json",
    Enabled = false, Busy = false, Last = 0,
    Status = L("待機中"), Done = {}, Result = {}, Order = {}, Remote = nil,
}
local REASON = {
    Success = L("受け取り済み"), AlreadyRedeemed = L("入力済み"), Expired = L("期限切れ"),
    UnknownCode = L("存在しない"), InvalidCode = L("無効"), RateLimited = L("混雑中"), NoRemote = L("送れません"),
}
pcall(function()
    if type(isfile) == "function" and isfile(Codes.File) then
        local saved = HttpService:JSONDecode(readfile(Codes.File))
        if type(saved) == "table" then Codes.Done = saved end
    end
end)
function Codes.Save()
    pcall(function()
        if type(makefolder) == "function" and type(isfolder) == "function" and not isfolder("Larphub") then makefolder("Larphub") end
        writefile(Codes.File, HttpService:JSONEncode(Codes.Done))
    end)
end
function Codes.GetRemote()
    if Codes.Remote and Codes.Remote.Parent then return Codes.Remote end
    local svc = RemoteServices and RemoteServices:FindFirstChild("CodeService")
    local rf = svc and svc:FindFirstChild("RF")
    Codes.Remote = rf and rf:FindFirstChild("Redeem")
    return Codes.Remote
end
-- 内蔵の一覧 + Larphub/codes.txt + URL の一覧 (重なりは 1 つに)
function Codes.Collect()
    local out, seen = {}, {}
    local function add(c)
        c = string.match(tostring(c or ""), "^%s*(.-)%s*$")
        if c ~= "" and #c <= 40 and not string.find(c, "[%s<>\"]") and not seen[c] then
            seen[c] = true
            table.insert(out, c)
        end
    end
    local function addText(body)
        if type(body) ~= "string" or #body > 8000 or string.find(body, "<", 1, true) then return end
        for line in string.gmatch(body, "[^\r\n,]+") do add(line) end
    end
    for _, c in ipairs(Codes.List) do add(c) end
    pcall(function()
        if type(isfile) == "function" and isfile("Larphub/codes.txt") then addText(readfile("Larphub/codes.txt")) end
    end)
    local ok, body = pcall(function() return game:HttpGet(Codes.URL) end)
    if ok then addText(body) end
    return out
end
-- 1 つ送る。混雑中と言われたら少し待って送り直す
function Codes.RedeemOne(code)
    local rf = Codes.GetRemote()
    if not rf then return false, "NoRemote" end
    for attempt = 1, 4 do
        local res = isolated(rf.InvokeServer, rf, code)
        if type(res) == "table" then
            if res.Success == true then return true, "Success", res end
            if res.Reason ~= "RateLimited" then return false, tostring(res.Reason or "UnknownCode") end
        end
        task.wait(2 * attempt)
    end
    return false, "RateLimited"
end
local function rewardText(list)
    local parts = {}
    if type(list) == "table" then
        for _, r in pairs(list) do
            if type(r) == "table" then
                table.insert(parts, string.format("+%s %s", formatNumber(tonumber(r.Amount) or 1), tostring(r.DisplayName or r.Name or "?")))
            end
        end
    end
    return table.concat(parts, ", ")
end
function Codes.Note(code, reason)
    if not Codes.Result[code] then table.insert(Codes.Order, code) end
    Codes.Result[code] = reason
end
function Codes.RunAll(manual)
    if Codes.Busy then return end
    Codes.Busy = true
    Codes.Status = L("コードの一覧を読み込み中...")
    local list = Codes.Collect()
    local got, sent = 0, 0
    for _, code in ipairs(list) do
        if not scriptRunning then break end
        if Codes.Done[code] then
            Codes.Note(code, Codes.Done[code])
        elseif Codes.Result[code] ~= "UnknownCode" or manual then
            sent = sent + 1
            Codes.Status = string.format(L("入力中: %s"), code)
            local ok, reason, res = Codes.RedeemOne(code)
            Codes.Note(code, reason)
            if ok then
                got = got + 1
                local reward = rewardText(res and res.Rewards)
                notify({ Title = "Codes", Content = code .. (reward ~= "" and ("  ·  " .. reward) or ""), Type = "Success", Duration = 4 })
            end
            if reason == "Success" or reason == "AlreadyRedeemed" or reason == "Expired" then
                Codes.Done[code] = reason
                Codes.Save()
            end
            task.wait(1.2)
        end
    end
    Codes.Last = os.clock()
    Codes.Status = string.format(L("完了  ·  新しく %d 個受け取り (%s)"), got, os.date("%H:%M"))
    if manual and got == 0 then
        notify({ Title = "Codes", Content = sent == 0 and L("新しいコードはありません") or L("受け取れるコードはありませんでした"), Type = "Info", Duration = 3 })
    end
    Codes.Busy = false
end
-- ON の間は 10 分ごとに見直す (URL に足されたコードもすぐ拾う)
task.spawn(function()
    while scriptRunning do
        if Codes.Enabled and not Codes.Busy and (Codes.Last == 0 or os.clock() - Codes.Last > 600) then
            Codes.RunAll(false)
        end
        task.wait(5)
    end
end)

ExtraTab:CreateSection({ Name = "Codes", Icon = "ticket" })
local codeCard = ExtraTab:CreateParagraph({ Title = "○ off", Content = L("使えるコードをまとめて入力します。") })
live(1, function()
    local title = (Codes.Busy and "● " or (Codes.Enabled and "● auto  ·  " or "○ ")) .. tostring(Codes.Status)
    local lines = {}
    for _, code in ipairs(Codes.Order) do
        local r = Codes.Result[code]
        local mark = (r == "Success" or r == "AlreadyRedeemed") and "✓" or ((r == "Expired" or r == "UnknownCode") and "–" or "·")
        table.insert(lines, string.format("%s  %s  ·  %s", mark, code, REASON[r] or tostring(r)))
    end
    local content = #lines > 0 and table.concat(lines, "\n") or L("使えるコードをまとめて入力します。")
    return function()
        codeCard:Set({ Title = title, Content = content })
    end
end)

ExtraTab:CreateToggle({
    Name = "Auto Redeem Codes",
    Icon = "ticket-check",
    IconColor = Aozora.Colors.green,
    Desc = L("起動時と 10 分ごとに新しいコードを入力"),
    CurrentValue = false,
    Flag = "AutoRedeemCodes",
    Callback = function(v)
        Codes.Enabled = v
    end,
})

ExtraTab:CreateButton({
    Name = "Redeem All Now",
    Icon = "check-check",
    IconColor = Aozora.Colors.blue,
    Desc = L("今すぐ全部のコードを試す"),
    Callback = function()
        task.spawn(Codes.RunAll, true)
    end,
})

ExtraTab:CreateInput({
    Name = "Redeem Code",
    Icon = "keyboard",
    IconColor = Aozora.Colors.purple,
    Desc = L("一覧に無いコードを入力"),
    PlaceholderText = "CODE",
    RemoveTextAfterFocusLost = true,
    Callback = function(text, enter)
        local code = string.match(tostring(text or ""), "^%s*(.-)%s*$")
        if not enter or code == "" then return end
        task.spawn(function()
            local ok, reason, res = Codes.RedeemOne(code)
            Codes.Note(code, reason)
            if reason == "Success" or reason == "AlreadyRedeemed" or reason == "Expired" then
                Codes.Done[code] = reason
                Codes.Save()
            end
            local reward = ok and rewardText(res and res.Rewards) or ""
            notify({ Title = code, Content = ok and (reward ~= "" and reward or REASON.Success) or (REASON[reason] or reason),
                Type = ok and "Success" or "Warning", Duration = 3 })
        end)
    end,
})

-- ---- Titles ------------------------------------------------------------
-- 本物の称号はサーバーが条件を見て付ける (Rank = 累計コイン、特別な称号 = 条件達成)。
-- Unlock All は自分の画面だけで全部の称号を持っていることにして、好きな称号を付けて見せる
--   (頭の上の称号・チャットの [称号]・ゲームの Titles メニュー。他の人の画面では本物の称号のまま)
local Titles = {
    Config = nil, Auto = false, Choice = nil, Remote = nil, Options = { "Noob" }, Sig = "", RetryAt = 0,
    Visual = false,      -- Unlock All が ON
    Show = nil,          -- 見た目だけで付けている称号 (nil なら本物のまま)
    Added = { Owned = {}, Skipped = {} }, -- 自分で足したキー (OFF の時に消す)
    Real = nil,          -- 見た目を変える前の本物の称号
    Data = nil,          -- 最後に読んだプレイヤーデータ (フックの中では待てないので使い回す)
    Hooked = false,
}
pcall(function() Titles.Config = isolated(require, ReplicatedStorage.Shared.Titles.TitleConfig) end)

function Titles.GetRemote()
    if Titles.Remote and Titles.Remote.Parent then return Titles.Remote end
    local svc = RemoteServices and RemoteServices:FindFirstChild("TitleService")
    local rf = svc and svc:FindFirstChild("RF")
    Titles.Remote = rf and rf:FindFirstChild("EquipTitle")
    return Titles.Remote
end
-- 本当に持っているか (自分で足したキーは数えない)
function Titles.RealOwned(data, name)
    local cfg = Titles.Config
    if not (cfg and type(data) == "table" and type(name) == "string") then return false end
    if cfg.ProgressByName[name] then
        local life = cfg.GetLifetimeCoins(data)
        local rr = type(data.RankRewards) == "table" and data.RankRewards or {}
        local paid = type(rr.Paid) == "table" and rr.Paid or {}
        local skip = type(rr.Skipped) == "table" and rr.Skipped or {}
        local best = 1
        for i = #cfg.Progress, 2, -1 do
            local r = cfg.Progress[i]
            if r.CoinsRequired <= life or paid[r.Name] == true or (skip[r.Name] == true and not Titles.Added.Skipped[r.Name]) then
                best = i
                break
            end
        end
        for i, r in ipairs(cfg.Progress) do
            if r.Name == name then return i <= best end
        end
        return false
    end
    local owned = type(data.Titles) == "table" and data.Titles.Owned
    return type(owned) == "table" and owned[name] == true and not Titles.Added.Owned[name]
end
function Titles.RealRank(data)
    local cfg, top = Titles.Config, "Noob"
    for _, r in ipairs(cfg and cfg.Progress or {}) do
        if Titles.RealOwned(data, r.Name) then top = r.Name end
    end
    return top
end
-- 全部の称号 (Rank は低い順、その後に特別な称号)。onlyOwned なら本当に持っている物だけ
function Titles.List(data, onlyOwned)
    local cfg, out = Titles.Config, {}
    if not cfg then return out end
    for _, r in ipairs(cfg.Progress) do
        if not onlyOwned or Titles.RealOwned(data, r.Name) then table.insert(out, r.Name) end
    end
    for _, s in ipairs(cfg.GetSortedSpecial()) do
        if not onlyOwned or Titles.RealOwned(data, s.Name) then table.insert(out, s.Name) end
    end
    return out
end
function Titles.Equipped(data)
    local t = type(data) == "table" and data.Titles
    local v = type(t) == "table" and t.Equipped
    if Titles.Config and Titles.Config.Exists(v) then return v end
    return "Noob"
end
-- サーバーに付けてもらう (本当に持っている称号だけ)
function Titles.Equip(name)
    local rf = Titles.GetRemote()
    local data = getPlayerData()
    if not (rf and data and Titles.RealOwned(data, name)) then return false end
    Titles.Unshow()
    if Titles.Equipped(data) == name then return true end
    local res = isolated(rf.InvokeServer, rf, { Name = name })
    return type(res) == "table" and res.Success == true
end

-- ---- 見た目だけの称号 ----------------------------------------------------
-- 自分のデータに全部の称号を足す (ゲームのメニューで全部「持っている」表示になる)。
-- Rank は RankRewards.Skipped に足す (Paid に足すと報酬のポップアップが出るため)
function Titles.Inject(data)
    local cfg = Titles.Config
    if not (cfg and type(data) == "table") then return end
    if type(data.Titles) ~= "table" then data.Titles = {} end
    if type(data.Titles.Owned) ~= "table" then data.Titles.Owned = {} end
    for name in pairs(cfg.Special) do
        if data.Titles.Owned[name] ~= true then
            data.Titles.Owned[name] = true
            Titles.Added.Owned[name] = true
        end
    end
    if type(data.RankRewards) ~= "table" then data.RankRewards = {} end
    if type(data.RankRewards.Skipped) ~= "table" then data.RankRewards.Skipped = {} end
    for _, r in ipairs(cfg.Progress) do
        if data.RankRewards.Skipped[r.Name] ~= true then
            data.RankRewards.Skipped[r.Name] = true
            Titles.Added.Skipped[r.Name] = true
        end
    end
end
function Titles.Eject(data)
    if type(data) ~= "table" then return end
    local owned = type(data.Titles) == "table" and data.Titles.Owned
    local skip = type(data.RankRewards) == "table" and data.RankRewards.Skipped
    for name in pairs(Titles.Added.Owned) do
        if type(owned) == "table" then owned[name] = nil end
    end
    for name in pairs(Titles.Added.Skipped) do
        if type(skip) == "table" then skip[name] = nil end
    end
    Titles.Added = { Owned = {}, Skipped = {} }
end
-- 頭の上・チャット・メニューの称号を name にする (自分の画面だけ)
function Titles.Paint(name)
    local data = getPlayerData()
    if type(data) == "table" and type(data.Titles) == "table" then data.Titles.Equipped = name end
    pcall(function()
        if LocalPlayer:GetAttribute("Title") ~= name then LocalPlayer:SetAttribute("Title", name) end
    end)
    pcall(function()
        local char = LocalPlayer.Character
        for _, gui in ipairs(game:GetService("CollectionService"):GetTagged("Overhead")) do
            if gui:GetAttribute("OwnerId") == LocalPlayer.UserId or (char and gui:IsDescendantOf(char)) then
                if gui:GetAttribute("Title") ~= name then gui:SetAttribute("Title", name) end
            end
        end
    end)
end
-- 見た目だけで name を付ける (本物の称号は覚えておく)
function Titles.ShowTitle(name)
    local data = getPlayerData()
    if Titles.Show == nil and data and type(data.Titles) == "table" then Titles.Real = data.Titles.Equipped end
    Titles.Show = name
    Titles.Paint(name)
end
-- 見た目を本物の称号に戻す
function Titles.Unshow()
    if Titles.Show == nil then return end
    local real = Titles.Real or (Titles.Config and Titles.Config.Default) or "Noob"
    Titles.Show = nil
    Titles.Real = nil
    Titles.Paint(real)
end
function Titles.Restore()
    Titles.Unshow()
    local data = getPlayerData()
    if data then Titles.Eject(data) end
end
-- ゲームの Titles メニューの Equip ボタンでも見た目の称号を付けられるようにする
-- (持っていない称号を付けようとした時だけ、サーバーに送らずに見た目で付ける)
function Titles.Hook()
    if Titles.Hooked or type(hookmetamethod) ~= "function" or type(getnamecallmethod) ~= "function" then return end
    local rf = Titles.GetRemote()
    if not rf then return end
    Titles.Hooked = true
    local wrap = type(newcclosure) == "function" and newcclosure or function(f) return f end
    local old
    old = hookmetamethod(game, "__namecall", wrap(function(self, ...)
        if scriptRunning and Titles.Visual and self == rf and getnamecallmethod() == "InvokeServer" then
            local arg = ...
            local name = type(arg) == "table" and arg.Name
            if type(name) == "string" and Titles.Config and Titles.Config.Exists(name) then
                if not Titles.RealOwned(Titles.Data, name) then
                    task.spawn(Titles.ShowTitle, name)
                    return { Success = true }
                end
                task.spawn(Titles.Unshow)
            end
        end
        return old(self, ...)
    end))
end

-- 1 秒ごと: Unlock All の間は全部の称号を足し直し、見た目の称号を塗り直す (サーバーの更新で戻るため)
task.spawn(function()
    while scriptRunning do
        local data = getPlayerData()
        Titles.Data = data
        if data and Titles.Config then
            if Titles.Visual then
                pcall(Titles.Inject, data)
                if Titles.Show then
                    -- サーバーが本物の称号を変えた時は覚え直してから塗り直す
                    local cur = type(data.Titles) == "table" and data.Titles.Equipped
                    if cur ~= Titles.Show then Titles.Real = cur end
                    pcall(Titles.Paint, Titles.Show)
                end
            elseif Titles.Auto and os.clock() > Titles.RetryAt then
                local want = Titles.RealRank(data)
                if Titles.Equipped(data) ~= want and not Titles.Equip(want) then
                    Titles.RetryAt = os.clock() + 30
                end
            end
        end
        task.wait(1)
    end
end)

ExtraTab:CreateSection({ Name = "Titles", Icon = "badge-check" })
local titleCard = ExtraTab:CreateParagraph({ Title = "...", Content = "..." })
local titleDropdown
live(2, function()
    local data = getPlayerData()
    if not (data and Titles.Config) then
        return function() titleCard:Set({ Title = "Titles", Content = L("プレイヤーデータを読み込み中...") }) end
    end
    local all = Titles.List(data, false)
    local owned = Titles.List(data, true)
    local shown = Titles.Show or Titles.Equipped(data)
    local title = string.format(L("付けている称号: %s  ·  %d / %d 個"), tostring(shown), #owned, #all)
    local content
    if Titles.Visual then
        content = L("全部の称号を使えます (自分の画面だけ)。\nゲームの Titles メニューか下の一覧から付けられます。")
    else
        local cfg = Titles.Config
        local nextRank = cfg.GetNextRank(data)
        content = L("持っている称号から付けられます。Unlock All で全部の称号を使えます。")
        if nextRank and Titles.RealRank(data) ~= nextRank.Name then
            local have = cfg.GetLifetimeCoins(data)
            content = content .. "\n" .. string.format(L("次の Rank: %s  ·  累計コイン %s / %s"), nextRank.Name, formatNumber(have), formatNumber(nextRank.CoinsRequired))
        end
    end
    local options = Titles.Visual and all or owned
    local sig = (Titles.Visual and "v|" or "o|") .. table.concat(options, "|")
    local changed = sig ~= Titles.Sig and #options > 0
    if changed then
        Titles.Sig = sig
        Titles.Options = options
    end
    return function()
        titleCard:Set({ Title = title, Content = content })
        if changed and titleDropdown then titleDropdown:Refresh(options, true) end
    end
end)

ExtraTab:CreateToggle({
    Name = "Unlock All Titles",
    Icon = "lock-open",
    IconColor = Aozora.Colors.pink,
    Desc = L("全部の称号を使えるように (自分の画面だけ)"),
    CurrentValue = false,
    Flag = "TitleUnlockAll",
    Callback = function(v)
        Titles.Visual = v
        task.spawn(function()
            if v then
                Titles.Hook()
                local data = getPlayerData()
                if data then pcall(Titles.Inject, data) end
            else
                pcall(Titles.Restore)
            end
        end)
    end,
})

titleDropdown = ExtraTab:CreateDropdown({
    Name = "Equip Title",
    Icon = "badge-check",
    IconColor = Aozora.Colors.yellow,
    Desc = L("選んだ称号を付ける"),
    Options = Titles.Options,
    Placeholder = "-",
    AllowNone = false,
    Flag = "EquipTitleChoice",
    Callback = function(opt)
        if type(opt) == "table" then opt = opt[1] end
        if type(opt) ~= "string" or opt == "" then return end
        Titles.Choice = opt
        task.spawn(function()
            -- 設定の読み込み直後はデータがまだ無いことがあるので少し待つ
            local deadline = os.clock() + 20
            while scriptRunning and not getPlayerData() and os.clock() < deadline do task.wait(1) end
            if Titles.Choice ~= opt then return end
            local data = getPlayerData()
            if not data then return end
            if Titles.RealOwned(data, opt) then
                if Titles.Equip(opt) then
                    notify({ Title = "Titles", Content = string.format(L("%s を付けました"), opt), Type = "Success", Duration = 2 })
                end
            elseif Titles.Visual then
                Titles.ShowTitle(opt)
                notify({ Title = "Titles", Content = string.format(L("%s を付けました (自分の画面だけ)"), opt), Type = "Success", Duration = 2 })
            end
        end)
    end,
})

ExtraTab:CreateToggle({
    Name = "Auto Highest Rank",
    Icon = "trending-up",
    IconColor = Aozora.Colors.green,
    Desc = L("Rank が上がったら一番上の Rank を付ける"),
    CurrentValue = false,
    Flag = "AutoHighestTitle",
    DependsOn = { Flag = "TitleUnlockAll", Value = false },
    Callback = function(v)
        Titles.Auto = v
        Titles.RetryAt = 0
    end,
})
end)

-- ========================================================================
-- Home: あいさつ + fps/ping (ライブラリ) の下に、状態と全部のスイッチ
-- ========================================================================
run(function()
local Home = Window.Home
if not Home then return end

-- ---- Announcements: お知らせ。あいさつのカードのすぐ下に出す ------------------
-- 書き換えるのは Version / Date / Messages だけ
local NEWS = {
    Version = "1.0",
    Date = { 2026, 11, 8 },
    Messages = {
        L("Larphub v1.0 をリリースしました"),
        L("新しいコードやアップデートは Discord でお知らせします"),
    },
}
run(function()
    local scroll = Home._scroll
    if not scroll then return end
    local Th, Fo = Aozora.Theme, Aozora.Fonts
    local MONTHS = { "Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec" }
    local function dateText(d)
        if Lang.Code == "ja" then return string.format("%d/%d/%d", d[1], d[2], d[3]) end
        return string.format("%s %d, %d", MONTHS[d[2]], d[3], d[1])
    end
    local function make(class, props)
        local o = Instance.new(class)
        for k, v in pairs(props) do
            if k ~= "Parent" then o[k] = v end
        end
        o.Parent = props.Parent
        return o
    end
    local function text(props)
        props.BackgroundTransparency = 1
        props.FontFace = props.FontFace or Fo.Regular
        props.TextSize = props.TextSize or 13
        props.TextColor3 = props.TextColor3 or Th.Text
        props.TextXAlignment = props.TextXAlignment or Enum.TextXAlignment.Left
        return make("TextLabel", props)
    end
    local function round(o, r) make("UICorner", { CornerRadius = r or UDim.new(0, 8), Parent = o }) end

    -- あいさつのカード (一番前) の次に入れるため、後ろの物を 1 つずつ下げる
    local first
    for _, c in ipairs(scroll:GetChildren()) do
        if c:IsA("GuiObject") and (not first or c.LayoutOrder < first.LayoutOrder) then first = c end
    end
    local slot = first and first.LayoutOrder + 1 or 1
    for _, c in ipairs(scroll:GetChildren()) do
        if c:IsA("GuiObject") and c.LayoutOrder >= slot then c.LayoutOrder = c.LayoutOrder + 1 end
    end
    Home._order = (Home._order or 0) + 1

    local card = make("Frame", {
        Name = "LarphubNews", Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundColor3 = Th.Surface2, BorderSizePixel = 0, LayoutOrder = slot, Parent = scroll,
    })
    round(card, UDim.new(0, 16))
    make("UIStroke", { Color = Th.Stroke, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = card })
    make("UIPadding", { PaddingLeft = UDim.new(0, 16), PaddingRight = UDim.new(0, 16), PaddingTop = UDim.new(0, 14), PaddingBottom = UDim.new(0, 14), Parent = card })
    make("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 10), Parent = card })

    -- 見出し: アイコン / Announcements / 日付 · 右に版の番号
    local head = make("Frame", { Size = UDim2.new(1, 0, 0, 34), BackgroundTransparency = 1, LayoutOrder = 1, Parent = card })
    local tile = make("Frame", { Size = UDim2.fromOffset(34, 34), BackgroundColor3 = Th.Accent, BackgroundTransparency = 0.82, Parent = head })
    round(tile, UDim.new(0, 10))
    pcall(function()
        local id = Acon and Acon:Get("megaphone")
        if type(id) == "string" and id ~= "" then
            make("ImageLabel", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(17, 17),
                BackgroundTransparency = 1, ScaleType = Enum.ScaleType.Fit, Image = id, ImageColor3 = Th.Accent, Parent = tile })
        end
    end)
    if #tile:GetChildren() <= 1 then
        text({ Size = UDim2.fromScale(1, 1), Text = "!", FontFace = Fo.Bold, TextSize = 17, TextColor3 = Th.Accent,
            TextXAlignment = Enum.TextXAlignment.Center, Parent = tile })
    end
    text({ Position = UDim2.fromOffset(46, 0), Size = UDim2.new(1, -120, 0, 18), Text = "Announcements", FontFace = Fo.Bold, TextSize = 15, Parent = head })
    text({ Position = UDim2.fromOffset(46, 18), Size = UDim2.new(1, -120, 0, 16), Text = dateText(NEWS.Date), TextSize = 12, TextColor3 = Th.Muted, Parent = head })
    local ver = text({ AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0), Size = UDim2.fromOffset(0, 22),
        AutomaticSize = Enum.AutomaticSize.X, Text = "v" .. NEWS.Version, FontFace = Fo.Bold, TextSize = 12, TextColor3 = Th.Accent,
        TextXAlignment = Enum.TextXAlignment.Center, Parent = head })
    ver.BackgroundTransparency = 0.85
    ver.BackgroundColor3 = Th.Accent
    round(ver, UDim.new(1, 0))
    make("UIPadding", { PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10), Parent = ver })

    make("Frame", { Size = UDim2.new(1, 0, 0, 1), BackgroundColor3 = Th.Stroke, BorderSizePixel = 0, LayoutOrder = 2, Parent = card })

    -- 本文: 1 行ずつ、左に小さな点
    local body = make("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = 3, Parent = card })
    make("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 7), Parent = body })
    for i, msg in ipairs(NEWS.Messages) do
        local row = make("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = i, Parent = body })
        local dot = make("Frame", { Position = UDim2.fromOffset(2, 6), Size = UDim2.fromOffset(6, 6), BackgroundColor3 = Th.Accent, BorderSizePixel = 0, Parent = row })
        round(dot, UDim.new(1, 0))
        text({ Position = UDim2.fromOffset(18, 0), Size = UDim2.new(1, -18, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Text = msg,
            TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top, Parent = row })
    end

    -- 下: Discord ボタン
    local foot = make("Frame", { Size = UDim2.new(1, 0, 0, 28), BackgroundTransparency = 1, LayoutOrder = 4, Parent = card })
    local discord = make("TextButton", {
        AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 0), Size = UDim2.fromOffset(0, 28),
        AutomaticSize = Enum.AutomaticSize.X, BackgroundColor3 = Th.Accent, BackgroundTransparency = 0.82, AutoButtonColor = false,
        Text = "Discord", FontFace = Fo.Medium, TextSize = 12, TextColor3 = Th.Accent, Parent = foot,
    })
    round(discord, UDim.new(1, 0))
    make("UIPadding", { PaddingLeft = UDim.new(0, 14), PaddingRight = UDim.new(0, 14), Parent = discord })
    discord.MouseEnter:Connect(function() discord.BackgroundTransparency = 0.7 end)
    discord.MouseLeave:Connect(function() discord.BackgroundTransparency = 0.82 end)
    discord.MouseButton1Click:Connect(function()
        local ok, link = Aozora:JoinDiscord(Aozora.DiscordInvite)
        notify({ Title = "Discord", Content = ok and (L("招待リンクをコピーしました: ") .. tostring(link)) or L("開けませんでした"), Type = "Info", Duration = 3 })
    end)
end)

Home:CreateSection({ Name = "Status", Icon = "activity" })

local overview = Home:CreateParagraph({ Title = "...", Content = "..." })
live(1, function()
    local data = getPlayerData()
    local coins = data and World.Coins(data) or 0
    local gems = data and World.Gems(data) or 0
    local rebirths = data and World.Rebirths(data) or 0

    local rebirthLine
    local bestSlot = getBestAffordableSlot()
    if bestSlot then
        local amt = getRebirthSlotInfo(bestSlot)
        rebirthLine = string.format("rebirth: slot %d (+%s) ready", bestSlot, formatNumber(amt))
    else
        local _, price = getRebirthSlotInfo(1)
        rebirthLine = string.format("rebirth: next at %s coins", formatNumber(price))
    end

    local best = getBestAffordableEgg(Hatch.Count)
    local map = getOwnedNormalPets()
    local req = Golden.PerCraft or 6
    local petsTotal, goldenReady = 0, 0
    for _, info in pairs(map) do
        petsTotal = petsTotal + info.Count
        goldenReady = goldenReady + math.max(math.floor((info.Count - (Golden.KeepOne and 1 or 0)) / req), 0)
    end
    local digsLeft = 10
    if Dig.GetAllowance then digsLeft = tonumber((Dig.GetAllowance())) or 10 end

    local skills = 0
    local unlockedSkills = data and type(data.SkillTree) == "table" and data.SkillTree.Unlocked
    if type(unlockedSkills) == "table" then
        for _, v in pairs(unlockedSkills) do
            if v == true then skills = skills + 1 end
        end
    end

    local wkey = World.Key(data)
    local wcfg = World.Cfg(wkey)
    local title = string.format("%s  ·  %s %s  ·  %s %s  ·  rebirths %s", World.Name(wkey), string.lower(tostring(wcfg.CoinName or "coins")), formatNumber(coins),
        string.lower(tostring(wcfg.GemName or "gems")), formatNumber(gems), formatNumber(rebirths))
    local content = table.concat({
        rebirthLine,
        string.format("egg: %s  ·  %s hatched this session", best and best.Name or "-", formatNumber(hatchTracker.totalHatched)),
        string.format("pets: %d normal  ·  %d golden ready", petsTotal, goldenReady),
        string.format("break: %s  ·  dig: %d / 10 left  ·  skills: %d unlocked (%s)",
            Chest.BreakEnabled and tostring(Chest.StatusText) or "off", digsLeft, skills, Skill.Enabled and "auto" or "off"),
    }, "\n")
    return function()
        overview:Set({ Title = title, Content = content })
    end
end)

Home:CreateSection({ Name = "Quick Switches", Icon = "toggle-right" })
mirrorToggle(Home, "AutoTapEnabled", { Name = "Auto Tap", Icon = "zap", Color = Aozora.Colors.green, Desc = L("Farm タブと同じスイッチ") })
mirrorToggle(Home, "AutoRebirthEnabled", { Name = "Auto Rebirth", Icon = "rotate-cw", Color = Aozora.Colors.green, Desc = L("Farm タブと同じスイッチ") })
mirrorToggle(Home, "AutoSkillTreeEnabled", { Name = "Auto Skill Tree", Icon = "git-branch", Color = Aozora.Colors.teal, Desc = L("Skills タブと同じスイッチ") })
mirrorToggle(Home, "AutoClaimTapChest", { Name = "Auto Tap Chest", Icon = "package-open", Color = Aozora.Colors.yellow, Desc = L("Bonus タブと同じスイッチ") })
mirrorToggle(Home, "AutoShrineEnabled", { Name = "Auto Shrine", Icon = "sparkle", Color = Aozora.Colors.purple, Desc = L("Bonus タブと同じスイッチ") })
mirrorToggle(Home, "AutoPetDefense", { Name = "Auto Pet Defense", Icon = "shield", Color = Aozora.Colors.green, Desc = L("Minigames タブと同じスイッチ") })
mirrorToggle(Home, "AutoFishing", { Name = "Auto Fishing", Icon = "fish", Color = Aozora.Colors.blue, Desc = L("Minigames タブと同じスイッチ") })
mirrorToggle(Home, "AutoDiamond", { Name = "Auto Diamond", Icon = "gem", Color = Aozora.Colors.blue, Desc = L("Craft タブと同じスイッチ") })
mirrorToggle(Home, "AutoRainbow", { Name = "Auto Rainbow", Icon = "rainbow", Color = Aozora.Colors.pink, Desc = L("Craft タブと同じスイッチ") })
mirrorToggle(Home, "AutoHoneyPot", { Name = "Auto Honey Pot", Icon = "cooking-pot", Color = Aozora.Colors.yellow, Desc = L("Craft タブと同じスイッチ") })
mirrorToggle(Home, "AutoEnchant", { Name = "Auto Enchant", Icon = "wand-sparkles", Color = Aozora.Colors.purple, Desc = L("Enchant タブと同じスイッチ") })
mirrorToggle(Home, "AutoExpedition", { Name = "Auto Expedition", Icon = "sailboat", Color = Aozora.Colors.teal, Desc = L("Pets タブと同じスイッチ") })
mirrorToggle(Home, "AutoFusion", { Name = "Auto Fusion", Icon = "atom", Color = Aozora.Colors.red, Desc = L("Craft タブと同じスイッチ") })
mirrorToggle(Home, "AutoShinyStars", { Name = "Auto Shiny Stars", Icon = "star", Color = Aozora.Colors.yellow, Desc = L("Bonus タブと同じスイッチ") })
mirrorToggle(Home, "AutoLuckyDucky", { Name = "Auto Lucky Ducky", Icon = "bird", Color = Aozora.Colors.yellow, Desc = L("Bonus タブと同じスイッチ") })
mirrorToggle(Home, "AutoIslandUnlock", { Name = "Auto Island Unlocker", Icon = "map", Color = Aozora.Colors.green, Desc = L("Farm タブと同じスイッチ") })
mirrorToggle(Home, "AutoHatchEnabled", { Name = "Auto Hatch", Icon = "sparkles", Color = Aozora.Colors.green, Desc = L("Hatch タブと同じスイッチ") })
mirrorToggle(Home, "AutoEquipBestEnabled", { Name = "Auto Equip Best", Icon = "shield-plus", Color = Aozora.Colors.green, Desc = L("Pets タブと同じスイッチ") })
mirrorToggle(Home, "AutoGoldenEnabled", { Name = "Auto Golden", Icon = "crown", Color = Aozora.Colors.yellow, Desc = L("Craft タブと同じスイッチ") })
mirrorToggle(Home, "ChestBreakEnabled", { Name = "Auto Break", Icon = "swords", Color = Aozora.Colors.orange, Desc = L("Break タブと同じスイッチ") })
mirrorToggle(Home, "AutoDigEnabled", { Name = "Auto Dig", Icon = "shovel", Color = Aozora.Colors.orange, Desc = L("Minigames タブと同じスイッチ") })
mirrorToggle(Home, "AutoClaimIndexRewards", { Name = "Index Rewards", Icon = "book-open", Color = Aozora.Colors.teal, Desc = L("Farm タブと同じスイッチ") })
mirrorToggle(Home, "AutoCollectQuests", { Name = "Quest Rewards", Icon = "scroll", Color = Aozora.Colors.teal, Desc = L("Farm タブと同じスイッチ") })
mirrorToggle(Home, "AutoRedeemCodes", { Name = "Auto Redeem Codes", Icon = "ticket-check", Color = Aozora.Colors.green, Desc = L("Extras タブと同じスイッチ") })
mirrorToggle(Home, "AutoUsePotions", { Name = "Auto Use Potions", Icon = "flask-round", Color = Aozora.Colors.green, Desc = L("Items タブと同じスイッチ") })
mirrorToggle(Home, "AutoLuckyEggs", { Name = "Auto Lucky Eggs", Icon = "egg", Color = Aozora.Colors.purple, Desc = L("Events タブと同じスイッチ") })
mirrorToggle(Home, "AutoPopBalloons", { Name = "Auto Pop Balloons", Icon = "circle-dot", Color = Aozora.Colors.red, Desc = L("Events タブと同じスイッチ") })
mirrorToggle(Home, "AutoCatchPigs", { Name = "Auto Catch Pigs", Icon = "piggy-bank", Color = Aozora.Colors.pink, Desc = L("Events タブと同じスイッチ") })
mirrorToggle(Home, "AutoCloudRain", { Name = "Auto Cloud Rain", Icon = "cloud-rain", Color = Aozora.Colors.blue, Desc = L("Events タブと同じスイッチ") })
mirrorToggle(Home, "AutoBouncyLicense", { Name = "Auto Bouncy Ball License", Icon = "circle", Color = Aozora.Colors.blue, Desc = L("Events タブと同じスイッチ") })
end)

-- ========================================================================
-- Finalize
-- ========================================================================
-- サイドバー: タブをグループに分けて並べ直す (Aozora はボタンの LayoutOrder 順に並べる)
pcall(function()
    local order = { "Home", "#ファーム", "Farm", "Skills", "#ペット", "Hatch", "Pets", "Craft", "Enchant", "Items",
        "#ワールド", "Break", "Bonus", "Events", "Minigames", "Extras", "#システム", "Player", "Webhook", "Settings" }
    local byName, used = {}, {}
    for _, tab in ipairs(Window.Tabs or {}) do byName[tab.Name] = tab end
    local list = Window.TabList
    local n = 0
    for _, name in ipairs(order) do
        n = n + 1
        if string.sub(name, 1, 1) == "#" then
            if list then
                local lbl = Instance.new("TextLabel")
                lbl.Name = "LarphubGroup"
                lbl.BackgroundTransparency = 1
                lbl.Size = UDim2.new(1, 0, 0, 22)
                lbl.Text = "  " .. L(string.sub(name, 2))
                lbl.TextXAlignment = Enum.TextXAlignment.Left
                lbl.TextYAlignment = Enum.TextYAlignment.Bottom
                lbl.TextSize = 11
                lbl.Font = Enum.Font.GothamBold
                lbl.TextColor3 = (Aozora.Theme and Aozora.Theme.Muted) or Color3.fromRGB(140, 145, 160)
                lbl.TextTransparency = 0.2
                lbl.LayoutOrder = n
                lbl.Parent = list
            end
        elseif byName[name] and byName[name]._button then
            byName[name]._button.LayoutOrder = n
            used[name] = true
        end
    end
    for _, tab in ipairs(Window.Tabs or {}) do
        if not used[tab.Name] and tab._button then
            n = n + 1
            tab._button.LayoutOrder = n
        end
    end
end)
Window:SelectTab("Home")
Aozora:LoadConfiguration()