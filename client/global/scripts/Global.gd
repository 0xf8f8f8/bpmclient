extends Node
var isRelease = true
var isInIntro = false
var isInPreGame = false
const clientReleaseVersion = 10000
const clientReleaseStr = "1.0.0"
const clientRelease = "global"
var lockParralax = false
signal moveBgParralax
signal enterSongSelection
signal exitSongSelection
signal enterSettings
signal exitSettings
signal backScreen
signal skipIntro
var songSelected = 1
var originalPositionViewport
var currentScreen = "main"
var bpmQuality = 2
var currentLangSupport = {"zh_CN":"简体中文", "en_US":"English (USA)", "es_MX":"Español (LATAM)"}
