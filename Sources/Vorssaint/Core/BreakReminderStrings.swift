// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Vorssaint

import Foundation

/// Strings for Break reminder. Same contract as the other FeatureStrings
/// structs: memberwise init with labeled arguments in declaration order, one
/// static per language, all in this file. The wording names what to do and
/// claims no health outcome, and nothing scolds a skipped break.
struct BreakReminderStrings {
    let pageTitle: String
    let hubDescription: String
    let enable: String
    let enableCaption: String
    let shortBreak: String
    let every: String
    let lookAwayFor: String
    let longBreak: String
    let longCaption: String
    let restFor: String
    /// "%d min"
    let minutesFormat: String
    /// "%d s"
    let secondsFormat: String
    let style: String
    let styleIsland: String
    let stylePill: String
    let styleDim: String
    let styleCaption: String
    let shortSound: String
    let longSound: String
    let soundNone: String
    let windChime: String
    let soundCaption: String
    let waitTitle: String
    let waitMicrophone: String
    let waitCamera: String
    let allowDuringMedia: String
    let allowDuringMediaCaption: String
    let waitCaption: String
    let lookAway: String
    let restAway: String
    let skip: String
    let snooze: String
    let pauseHour: String
    let pauseTomorrow: String
    let resume: String
    /// "Paused until %@"
    let pausedUntilFormat: String
    /// "Next break in %@"
    let nextBreakFormat: String

    func minutes(_ value: Int) -> String { String(format: minutesFormat, value) }
    func seconds(_ value: Int) -> String { String(format: secondsFormat, value) }
}

extension FeatureStrings {
    static func breakReminder(_ language: AppLanguage) -> BreakReminderStrings {
        switch language {
        case .enUS: return .enUS
        case .ptBR: return .ptBR
        case .tr: return .tr
        case .ru: return .ru
        case .es: return .es
        case .sk: return .sk
        case .de: return .de
        case .fr: return .fr
        case .it: return .it
        case .ja: return .ja
        case .ko: return .ko
        case .zhHans: return .zhHans
        case .zhTW: return .zhTW
        case .zhHK: return .zhHK
        case .uk: return .uk
        }
    }
}

extension BreakReminderStrings {
    static let enUS = BreakReminderStrings(
        pageTitle: "Break reminder",
        hubDescription: "A quiet countdown every so often to look into the distance, and now and then a longer break.",
        enable: "Remind me to take breaks",
        enableCaption: "Only time at the Mac counts. Time away from it counts as a break.",
        shortBreak: "Short break",
        every: "Every",
        lookAwayFor: "Look away for",
        longBreak: "Long break",
        longCaption: "A longer rest away from the screen. It takes the place of the short break due at the same time.",
        restFor: "Rest for",
        minutesFormat: "%d min",
        secondsFormat: "%d s",
        style: "Show breaks",
        styleIsland: "In the Dynamic Island",
        stylePill: "As a small pill",
        styleDim: "Pill and soft dimming",
        styleCaption: "No sound, no focus change, and typing carries on. Without the island, the pill shows instead.",
        shortSound: "Short break sound",
        longSound: "Long break sound",
        soundNone: "None",
        windChime: "Wind chime",
        soundCaption: "Plays once as a break starts, at the alert volume set in Sound settings.",
        waitTitle: "Wait while",
        waitMicrophone: "The microphone is in use",
        waitCamera: "The camera is in use",
        allowDuringMedia: "Breaks during full-screen video and presentations",
        allowDuringMediaCaption: "Off, a break waits until the video or presentation is over, then shows 30 seconds later. The countdown keeps running either way.",
        waitCaption: "A break that falls due shows 30 seconds after, and only one, however long it waited.",
        lookAway: "Look into the distance",
        restAway: "Time for a longer break",
        skip: "Skip",
        snooze: "In 5 min",
        pauseHour: "Pause for 1 hour",
        pauseTomorrow: "Pause until tomorrow",
        resume: "Resume breaks",
        pausedUntilFormat: "Paused until %@",
        nextBreakFormat: "Next break in %@"
    )

    static let ptBR = BreakReminderStrings(
        pageTitle: "Lembrete de pausa",
        hubDescription: "Uma contagem discreta de tempos em tempos para olhar ao longe e, de vez em quando, uma pausa mais longa.",
        enable: "Lembrar de fazer pausas",
        enableCaption: "Só conta o tempo diante do Mac. O tempo longe dele conta como pausa.",
        shortBreak: "Pausa curta",
        every: "A cada",
        lookAwayFor: "Olhar ao longe por",
        longBreak: "Pausa longa",
        longCaption: "Um descanso maior longe da tela. Substitui a pausa curta prevista para o mesmo momento.",
        restFor: "Descansar por",
        minutesFormat: "%d min",
        secondsFormat: "%d s",
        style: "Mostrar pausas",
        styleIsland: "Na Dynamic Island",
        stylePill: "Em uma pequena pílula",
        styleDim: "Pílula e escurecimento suave",
        styleCaption: "Sem som, sem tirar o foco e a digitação continua. Sem a ilha, a pílula aparece no lugar.",
        shortSound: "Som da pausa curta",
        longSound: "Som da pausa longa",
        soundNone: "Nenhum",
        windChime: "Sino de vento",
        soundCaption: "Toca uma vez quando a pausa começa, no volume de alerta definido nos ajustes de Som.",
        waitTitle: "Esperar enquanto",
        waitMicrophone: "O microfone está em uso",
        waitCamera: "A câmera está em uso",
        allowDuringMedia: "Pausas durante vídeos e apresentações em tela cheia",
        allowDuringMediaCaption: "Desligado, a pausa espera o vídeo ou a apresentação terminar e aparece 30 segundos depois. A contagem continua de qualquer forma.",
        waitCaption: "Uma pausa que vence aparece 30 segundos depois, e só uma, por mais que tenha esperado.",
        lookAway: "Olhe ao longe",
        restAway: "Hora de uma pausa mais longa",
        skip: "Pular",
        snooze: "Em 5 min",
        pauseHour: "Pausar por 1 hora",
        pauseTomorrow: "Pausar até amanhã",
        resume: "Retomar pausas",
        pausedUntilFormat: "Pausado até %@",
        nextBreakFormat: "Próxima pausa em %@"
    )

    static let tr = BreakReminderStrings(
        pageTitle: "Mola hatırlatıcısı",
        hubDescription: "Ara sıra uzağa bakmak için sessiz bir geri sayım, arada bir de daha uzun bir mola.",
        enable: "Mola vermemi hatırlat",
        enableCaption: "Yalnızca Mac başında geçen süre sayılır. Uzakta geçen süre mola sayılır.",
        shortBreak: "Kısa mola",
        every: "Her",
        lookAwayFor: "Uzağa bakma süresi",
        longBreak: "Uzun mola",
        longCaption: "Ekrandan uzakta daha uzun bir dinlenme. Aynı anda gelen kısa molanın yerini alır.",
        restFor: "Dinlenme süresi",
        minutesFormat: "%d dk",
        secondsFormat: "%d sn",
        style: "Molaları göster",
        styleIsland: "Dynamic Island’da",
        stylePill: "Küçük bir hap olarak",
        styleDim: "Hap ve hafif karartma",
        styleCaption: "Ses yok, odak değişmez, yazmaya devam edilir. Ada kapalıysa yerine hap görünür.",
        shortSound: "Kısa mola sesi",
        longSound: "Uzun mola sesi",
        soundNone: "Yok",
        windChime: "Rüzgâr çanı",
        soundCaption: "Mola başladığında, Ses ayarlarındaki uyarı düzeyinde bir kez çalar.",
        waitTitle: "Şu durumda bekle",
        waitMicrophone: "Mikrofon kullanılıyor",
        waitCamera: "Kamera kullanılıyor",
        allowDuringMedia: "Tam ekran video ve sunumlarda molalar",
        allowDuringMediaCaption: "Kapalıyken mola, video veya sunum bitene kadar bekler ve 30 saniye sonra görünür. Geri sayım her durumda sürer.",
        waitCaption: "Vakti gelen mola 30 saniye sonra görünür ve ne kadar beklerse beklesin yalnızca bir tane.",
        lookAway: "Uzağa bak",
        restAway: "Daha uzun bir mola zamanı",
        skip: "Atla",
        snooze: "5 dk sonra",
        pauseHour: "1 saat duraklat",
        pauseTomorrow: "Yarına kadar duraklat",
        resume: "Molaları sürdür",
        pausedUntilFormat: "%@ saatine kadar duraklatıldı",
        nextBreakFormat: "Sonraki mola %@ içinde"
    )

    static let ru = BreakReminderStrings(
        pageTitle: "Напоминание о перерыве",
        hubDescription: "Время от времени тихий отсчёт, чтобы посмотреть вдаль, а иногда и перерыв подольше.",
        enable: "Напоминать о перерывах",
        enableCaption: "Учитывается только время за Mac. Время вдали от него считается перерывом.",
        shortBreak: "Короткий перерыв",
        every: "Каждые",
        lookAwayFor: "Смотреть вдаль",
        longBreak: "Длинный перерыв",
        longCaption: "Отдых подольше вдали от экрана. Заменяет короткий перерыв, выпавший на то же время.",
        restFor: "Отдыхать",
        minutesFormat: "%d мин",
        secondsFormat: "%d с",
        style: "Показывать перерывы",
        styleIsland: "В Dynamic Island",
        stylePill: "Маленькой плашкой",
        styleDim: "Плашка и мягкое затемнение",
        styleCaption: "Без звука, фокус не меняется, набор текста продолжается. Без острова показывается плашка.",
        shortSound: "Звук короткого перерыва",
        longSound: "Звук длинного перерыва",
        soundNone: "Нет",
        windChime: "Музыка ветра",
        soundCaption: "Звучит один раз в начале перерыва, с громкостью предупреждений из настроек звука.",
        waitTitle: "Ждать, пока",
        waitMicrophone: "Используется микрофон",
        waitCamera: "Используется камера",
        allowDuringMedia: "Перерывы во время полноэкранного видео и презентаций",
        allowDuringMediaCaption: "Если выключено, перерыв ждёт окончания видео или презентации и появляется через 30 секунд. Отсчёт идёт в любом случае.",
        waitCaption: "Наступивший перерыв появится через 30 секунд после этого, и только один, сколько бы он ни ждал.",
        lookAway: "Посмотрите вдаль",
        restAway: "Время для перерыва подольше",
        skip: "Пропустить",
        snooze: "Через 5 мин",
        pauseHour: "Пауза на 1 час",
        pauseTomorrow: "Пауза до завтра",
        resume: "Возобновить перерывы",
        pausedUntilFormat: "Пауза до %@",
        nextBreakFormat: "Следующий перерыв через %@"
    )

    static let es = BreakReminderStrings(
        pageTitle: "Recordatorio de pausa",
        hubDescription: "Una cuenta atrás discreta cada cierto tiempo para mirar a lo lejos y, de vez en cuando, una pausa más larga.",
        enable: "Recordarme hacer pausas",
        enableCaption: "Solo cuenta el tiempo frente al Mac. El tiempo lejos de él cuenta como pausa.",
        shortBreak: "Pausa corta",
        every: "Cada",
        lookAwayFor: "Mirar a lo lejos durante",
        longBreak: "Pausa larga",
        longCaption: "Un descanso más largo lejos de la pantalla. Sustituye a la pausa corta prevista a la misma hora.",
        restFor: "Descansar durante",
        minutesFormat: "%d min",
        secondsFormat: "%d s",
        style: "Mostrar pausas",
        styleIsland: "En la Dynamic Island",
        stylePill: "Como una pequeña píldora",
        styleDim: "Píldora y atenuación suave",
        styleCaption: "Sin sonido, sin cambiar el foco y se puede seguir escribiendo. Sin la isla, aparece la píldora.",
        shortSound: "Sonido de la pausa corta",
        longSound: "Sonido de la pausa larga",
        soundNone: "Ninguno",
        windChime: "Campanilla de viento",
        soundCaption: "Suena una vez al empezar la pausa, con el volumen de alerta de los ajustes de Sonido.",
        waitTitle: "Esperar mientras",
        waitMicrophone: "El micrófono está en uso",
        waitCamera: "La cámara está en uso",
        allowDuringMedia: "Pausas durante vídeos y presentaciones a pantalla completa",
        allowDuringMediaCaption: "Desactivado, la pausa espera a que termine el vídeo o la presentación y aparece 30 segundos después. La cuenta atrás sigue en cualquier caso.",
        waitCaption: "Una pausa pendiente aparece 30 segundos después, y solo una, por mucho que haya esperado.",
        lookAway: "Mira a lo lejos",
        restAway: "Hora de una pausa más larga",
        skip: "Omitir",
        snooze: "En 5 min",
        pauseHour: "Pausar 1 hora",
        pauseTomorrow: "Pausar hasta mañana",
        resume: "Reanudar pausas",
        pausedUntilFormat: "En pausa hasta las %@",
        nextBreakFormat: "Próxima pausa en %@"
    )

    static let sk = BreakReminderStrings(
        pageTitle: "Pripomienka prestávky",
        hubDescription: "Z času na čas tiché odpočítavanie, aby ste sa pozreli do diaľky, a občas dlhšia prestávka.",
        enable: "Pripomínať prestávky",
        enableCaption: "Počíta sa len čas pri Macu. Čas mimo neho sa počíta ako prestávka.",
        shortBreak: "Krátka prestávka",
        every: "Každých",
        lookAwayFor: "Pozerať do diaľky",
        longBreak: "Dlhá prestávka",
        longCaption: "Dlhší oddych mimo obrazovky. Nahrádza krátku prestávku pripadajúcu na rovnaký čas.",
        restFor: "Oddychovať",
        minutesFormat: "%d min",
        secondsFormat: "%d s",
        style: "Zobrazovať prestávky",
        styleIsland: "V Dynamic Island",
        stylePill: "Ako malú kapsulu",
        styleDim: "Kapsula a jemné stmavenie",
        styleCaption: "Bez zvuku, bez zmeny zamerania a písanie pokračuje. Bez ostrova sa zobrazí kapsula.",
        shortSound: "Zvuk krátkej prestávky",
        longSound: "Zvuk dlhej prestávky",
        soundNone: "Žiadny",
        windChime: "Zvonkohra",
        soundCaption: "Zaznie raz na začiatku prestávky, s hlasitosťou upozornení z nastavení Zvuku.",
        waitTitle: "Počkať, kým",
        waitMicrophone: "Mikrofón sa používa",
        waitCamera: "Kamera sa používa",
        allowDuringMedia: "Prestávky počas videa a prezentácií na celej obrazovke",
        allowDuringMediaCaption: "Ak je vypnuté, prestávka počká na koniec videa alebo prezentácie a zobrazí sa o 30 sekúnd neskôr. Odpočítavanie beží v každom prípade.",
        waitCaption: "Splatná prestávka sa zobrazí o 30 sekúnd neskôr, a len jedna, nech čakala akokoľvek dlho.",
        lookAway: "Pozrite sa do diaľky",
        restAway: "Čas na dlhšiu prestávku",
        skip: "Preskočiť",
        snooze: "O 5 min",
        pauseHour: "Pozastaviť na 1 hodinu",
        pauseTomorrow: "Pozastaviť do zajtra",
        resume: "Obnoviť prestávky",
        pausedUntilFormat: "Pozastavené do %@",
        nextBreakFormat: "Ďalšia prestávka o %@"
    )

    static let de = BreakReminderStrings(
        pageTitle: "Pausenerinnerung",
        hubDescription: "Ab und zu ein leiser Countdown, um in die Ferne zu schauen, und hin und wieder eine längere Pause.",
        enable: "An Pausen erinnern",
        enableCaption: "Nur Zeit am Mac zählt. Zeit fern vom Mac zählt als Pause.",
        shortBreak: "Kurze Pause",
        every: "Alle",
        lookAwayFor: "In die Ferne schauen für",
        longBreak: "Lange Pause",
        longCaption: "Eine längere Erholung fern vom Bildschirm. Sie ersetzt die kurze Pause, die zur selben Zeit fällig wäre.",
        restFor: "Pause für",
        minutesFormat: "%d Min.",
        secondsFormat: "%d s",
        style: "Pausen anzeigen",
        styleIsland: "In der Dynamic Island",
        stylePill: "Als kleine Pille",
        styleDim: "Pille und sanftes Abdunkeln",
        styleCaption: "Kein Ton, kein Fokuswechsel, und Tippen geht weiter. Ohne Insel erscheint stattdessen die Pille.",
        shortSound: "Ton für kurze Pause",
        longSound: "Ton für lange Pause",
        soundNone: "Kein",
        windChime: "Windspiel",
        soundCaption: "Ertönt einmal zu Beginn der Pause, in der Warntonlautstärke aus den Ton-Einstellungen.",
        waitTitle: "Warten, solange",
        waitMicrophone: "Das Mikrofon verwendet wird",
        waitCamera: "Die Kamera verwendet wird",
        allowDuringMedia: "Pausen während Vollbild-Videos und Präsentationen",
        allowDuringMediaCaption: "Aus: Eine Pause wartet, bis das Video oder die Präsentation vorbei ist, und erscheint 30 Sekunden danach. Der Countdown läuft so oder so weiter.",
        waitCaption: "Eine fällige Pause erscheint 30 Sekunden danach, und nur eine, egal wie lange sie gewartet hat.",
        lookAway: "Schau in die Ferne",
        restAway: "Zeit für eine längere Pause",
        skip: "Überspringen",
        snooze: "In 5 Min.",
        pauseHour: "1 Stunde pausieren",
        pauseTomorrow: "Bis morgen pausieren",
        resume: "Pausen fortsetzen",
        pausedUntilFormat: "Pausiert bis %@",
        nextBreakFormat: "Nächste Pause in %@"
    )

    static let fr = BreakReminderStrings(
        pageTitle: "Rappel de pause",
        hubDescription: "De temps en temps, un décompte discret pour regarder au loin, et parfois une pause plus longue.",
        enable: "Me rappeler de faire des pauses",
        enableCaption: "Seul le temps passé devant le Mac compte. Le temps passé loin de lui compte comme une pause.",
        shortBreak: "Pause courte",
        every: "Toutes les",
        lookAwayFor: "Regarder au loin pendant",
        longBreak: "Pause longue",
        longCaption: "Un repos plus long loin de l’écran. Elle remplace la pause courte prévue au même moment.",
        restFor: "Se reposer pendant",
        minutesFormat: "%d min",
        secondsFormat: "%d s",
        style: "Afficher les pauses",
        styleIsland: "Dans la Dynamic Island",
        stylePill: "En petite pastille",
        styleDim: "Pastille et léger assombrissement",
        styleCaption: "Aucun son, aucun changement de focus, et la saisie continue. Sans l’île, la pastille s’affiche à la place.",
        shortSound: "Son de la pause courte",
        longSound: "Son de la pause longue",
        soundNone: "Aucun",
        windChime: "Carillon à vent",
        soundCaption: "Retentit une fois au début de la pause, au volume des alertes défini dans les réglages Son.",
        waitTitle: "Attendre tant que",
        waitMicrophone: "Le micro est utilisé",
        waitCamera: "La caméra est utilisée",
        allowDuringMedia: "Pauses pendant les vidéos et présentations en plein écran",
        allowDuringMediaCaption: "Désactivé, la pause attend la fin de la vidéo ou de la présentation et s’affiche 30 secondes après. Le décompte continue dans tous les cas.",
        waitCaption: "Une pause échue s’affiche 30 secondes après, et une seule, quel que soit le temps d’attente.",
        lookAway: "Regardez au loin",
        restAway: "C’est l’heure d’une pause plus longue",
        skip: "Passer",
        snooze: "Dans 5 min",
        pauseHour: "Suspendre 1 heure",
        pauseTomorrow: "Suspendre jusqu’à demain",
        resume: "Reprendre les pauses",
        pausedUntilFormat: "Suspendu jusqu’à %@",
        nextBreakFormat: "Prochaine pause dans %@"
    )

    static let it = BreakReminderStrings(
        pageTitle: "Promemoria pausa",
        hubDescription: "Ogni tanto un conto alla rovescia discreto per guardare lontano e, di quando in quando, una pausa più lunga.",
        enable: "Ricordami di fare pause",
        enableCaption: "Conta solo il tempo davanti al Mac. Il tempo lontano conta come pausa.",
        shortBreak: "Pausa breve",
        every: "Ogni",
        lookAwayFor: "Guardare lontano per",
        longBreak: "Pausa lunga",
        longCaption: "Un riposo più lungo lontano dallo schermo. Sostituisce la pausa breve prevista nello stesso momento.",
        restFor: "Riposare per",
        minutesFormat: "%d min",
        secondsFormat: "%d s",
        style: "Mostra le pause",
        styleIsland: "Nella Dynamic Island",
        stylePill: "Come piccola pillola",
        styleDim: "Pillola e leggero oscuramento",
        styleCaption: "Nessun suono, nessun cambio di focus e si continua a scrivere. Senza l’isola appare la pillola.",
        shortSound: "Suono della pausa breve",
        longSound: "Suono della pausa lunga",
        soundNone: "Nessuno",
        windChime: "Campanella a vento",
        soundCaption: "Suona una volta all’inizio della pausa, al volume degli avvisi impostato in Suono.",
        waitTitle: "Attendi mentre",
        waitMicrophone: "Il microfono è in uso",
        waitCamera: "La fotocamera è in uso",
        allowDuringMedia: "Pause durante video e presentazioni a tutto schermo",
        allowDuringMediaCaption: "Se disattivato, la pausa attende la fine del video o della presentazione e appare 30 secondi dopo. Il conto alla rovescia continua comunque.",
        waitCaption: "Una pausa scaduta appare 30 secondi dopo, e una sola, per quanto abbia atteso.",
        lookAway: "Guarda lontano",
        restAway: "È ora di una pausa più lunga",
        skip: "Salta",
        snooze: "Tra 5 min",
        pauseHour: "Sospendi per 1 ora",
        pauseTomorrow: "Sospendi fino a domani",
        resume: "Riprendi le pause",
        pausedUntilFormat: "Sospeso fino alle %@",
        nextBreakFormat: "Prossima pausa tra %@"
    )

    static let ja = BreakReminderStrings(
        pageTitle: "休憩リマインダー",
        hubDescription: "ときどき遠くを見るための控えめなカウントダウンと、ときおり長めの休憩を表示します。",
        enable: "休憩をリマインドする",
        enableCaption: "Macの前にいる時間だけを数えます。離れていた時間は休憩として数えます。",
        shortBreak: "短い休憩",
        every: "間隔",
        lookAwayFor: "遠くを見る時間",
        longBreak: "長い休憩",
        longCaption: "画面から離れて長めに休みます。同じ時刻の短い休憩の代わりになります。",
        restFor: "休む時間",
        minutesFormat: "%d分",
        secondsFormat: "%d秒",
        style: "休憩の表示",
        styleIsland: "Dynamic Islandに表示",
        stylePill: "小さなピルで表示",
        styleDim: "ピルと控えめな減光",
        styleCaption: "音は鳴らず、フォーカスも変わらず、入力もそのまま続けられます。アイランドがオフのときはピルを表示します。",
        shortSound: "短い休憩のサウンド",
        longSound: "長い休憩のサウンド",
        soundNone: "なし",
        windChime: "風鈴",
        soundCaption: "休憩の開始時に一度だけ、サウンド設定の通知音量で鳴ります。",
        waitTitle: "次の間は待つ",
        waitMicrophone: "マイクが使用中",
        waitCamera: "カメラが使用中",
        allowDuringMedia: "フルスクリーンの動画やプレゼンテーション中の休憩",
        allowDuringMediaCaption: "オフの場合、休憩は動画やプレゼンテーションが終わるまで待ち、その30秒後に表示されます。カウントダウンはどちらの場合も続きます。",
        waitCaption: "時間になった休憩はその30秒後に表示し、どれだけ待っても1回だけです。",
        lookAway: "遠くを見ましょう",
        restAway: "長めの休憩の時間です",
        skip: "スキップ",
        snooze: "5分後",
        pauseHour: "1時間停止",
        pauseTomorrow: "明日まで停止",
        resume: "休憩を再開",
        pausedUntilFormat: "%@まで停止中",
        nextBreakFormat: "次の休憩まで%@"
    )

    static let ko = BreakReminderStrings(
        pageTitle: "휴식 알림",
        hubDescription: "가끔 먼 곳을 보라는 조용한 카운트다운과, 이따금 더 긴 휴식을 알려 줍니다.",
        enable: "휴식 알림 받기",
        enableCaption: "Mac 앞에 있는 시간만 셉니다. 자리를 비운 시간은 휴식으로 칩니다.",
        shortBreak: "짧은 휴식",
        every: "간격",
        lookAwayFor: "먼 곳 보기",
        longBreak: "긴 휴식",
        longCaption: "화면에서 벗어나 더 길게 쉽니다. 같은 시간의 짧은 휴식을 대신합니다.",
        restFor: "휴식 시간",
        minutesFormat: "%d분",
        secondsFormat: "%d초",
        style: "휴식 표시",
        styleIsland: "Dynamic Island에",
        stylePill: "작은 알약 모양으로",
        styleDim: "알약과 부드러운 어둡게",
        styleCaption: "소리 없음, 포커스 변경 없음, 입력은 계속됩니다. 아일랜드가 꺼져 있으면 알약이 대신 표시됩니다.",
        shortSound: "짧은 휴식 소리",
        longSound: "긴 휴식 소리",
        soundNone: "없음",
        windChime: "풍경",
        soundCaption: "휴식이 시작될 때 사운드 설정의 알림 음량으로 한 번 울립니다.",
        waitTitle: "다음 동안 기다림",
        waitMicrophone: "마이크 사용 중",
        waitCamera: "카메라 사용 중",
        allowDuringMedia: "전체 화면 동영상과 프레젠테이션 중 휴식",
        allowDuringMediaCaption: "끄면 휴식은 동영상이나 프레젠테이션이 끝날 때까지 기다렸다가 30초 후에 표시됩니다. 카운트다운은 어느 쪽이든 계속됩니다.",
        waitCaption: "때가 된 휴식은 그로부터 30초 후에 하나만 표시됩니다. 오래 기다려도 쌓이지 않습니다.",
        lookAway: "먼 곳을 바라보세요",
        restAway: "조금 길게 쉴 시간입니다",
        skip: "건너뛰기",
        snooze: "5분 후",
        pauseHour: "1시간 일시 정지",
        pauseTomorrow: "내일까지 일시 정지",
        resume: "휴식 다시 시작",
        pausedUntilFormat: "%@까지 일시 정지됨",
        nextBreakFormat: "다음 휴식까지 %@"
    )

    static let zhHans = BreakReminderStrings(
        pageTitle: "休息提醒",
        hubDescription: "每隔一段时间轻声倒计时，提醒你望向远处，偶尔再来一次较长的休息。",
        enable: "提醒我休息",
        enableCaption: "只计算在 Mac 前的时间。离开的时间算作休息。",
        shortBreak: "短休息",
        every: "间隔",
        lookAwayFor: "望向远处",
        longBreak: "长休息",
        longCaption: "离开屏幕休息更久。它会代替同一时间到期的短休息。",
        restFor: "休息时长",
        minutesFormat: "%d 分钟",
        secondsFormat: "%d 秒",
        style: "显示方式",
        styleIsland: "在灵动岛中",
        stylePill: "小胶囊",
        styleDim: "胶囊加轻微变暗",
        styleCaption: "没有声音，不切换焦点，打字照常。灵动岛关闭时改用胶囊。",
        shortSound: "短休息提示音",
        longSound: "长休息提示音",
        soundNone: "无",
        windChime: "风铃",
        soundCaption: "休息开始时以“声音”设置中的提醒音量播放一次。",
        waitTitle: "以下情况时等待",
        waitMicrophone: "麦克风正在使用",
        waitCamera: "摄像头正在使用",
        allowDuringMedia: "全屏视频和演示期间休息",
        allowDuringMediaCaption: "关闭时，休息会等视频或演示结束，30 秒后再显示。倒计时始终照常进行。",
        waitCaption: "到期的休息会在之后 30 秒显示，无论等了多久都只显示一次。",
        lookAway: "望向远处",
        restAway: "该长休息一下了",
        skip: "跳过",
        snooze: "5 分钟后",
        pauseHour: "暂停 1 小时",
        pauseTomorrow: "暂停到明天",
        resume: "恢复休息提醒",
        pausedUntilFormat: "已暂停至 %@",
        nextBreakFormat: "距下次休息 %@"
    )

    static let zhTW = BreakReminderStrings(
        pageTitle: "休息提醒",
        hubDescription: "每隔一段時間輕聲倒數，提醒你望向遠方，偶爾再來一次較長的休息。",
        enable: "提醒我休息",
        enableCaption: "只計算在 Mac 前的時間。離開的時間算作休息。",
        shortBreak: "短休息",
        every: "間隔",
        lookAwayFor: "望向遠方",
        longBreak: "長休息",
        longCaption: "離開螢幕休息更久。它會取代同一時間到期的短休息。",
        restFor: "休息時長",
        minutesFormat: "%d 分鐘",
        secondsFormat: "%d 秒",
        style: "顯示方式",
        styleIsland: "在動態島中",
        stylePill: "小膠囊",
        styleDim: "膠囊加輕微變暗",
        styleCaption: "沒有聲音，不切換焦點，打字照常。動態島關閉時改用膠囊。",
        shortSound: "短休息提示聲",
        longSound: "長休息提示聲",
        soundNone: "無",
        windChime: "風鈴",
        soundCaption: "休息開始時以「聲音」設定中的提示音量播放一次。",
        waitTitle: "以下情況時等待",
        waitMicrophone: "麥克風正在使用",
        waitCamera: "相機正在使用",
        allowDuringMedia: "全螢幕影片與簡報期間休息",
        allowDuringMediaCaption: "關閉時，休息會等影片或簡報結束，30 秒後再顯示。倒數始終照常進行。",
        waitCaption: "到期的休息會在之後 30 秒顯示，無論等了多久都只顯示一次。",
        lookAway: "望向遠方",
        restAway: "該長休息一下了",
        skip: "略過",
        snooze: "5 分鐘後",
        pauseHour: "暫停 1 小時",
        pauseTomorrow: "暫停到明天",
        resume: "恢復休息提醒",
        pausedUntilFormat: "已暫停至 %@",
        nextBreakFormat: "距下次休息 %@"
    )

    static let zhHK = BreakReminderStrings(
        pageTitle: "休息提示",
        hubDescription: "每隔一段時間靜靜倒數，提你望向遠處，間中再來一次較長的休息。",
        enable: "提我休息",
        enableCaption: "只計算喺 Mac 前面嘅時間。離開咗嘅時間當作休息。",
        shortBreak: "短休息",
        every: "相隔",
        lookAwayFor: "望向遠處",
        longBreak: "長休息",
        longCaption: "離開螢幕休息耐啲。會取代同一時間到期嘅短休息。",
        restFor: "休息時長",
        minutesFormat: "%d 分鐘",
        secondsFormat: "%d 秒",
        style: "顯示方式",
        styleIsland: "喺動態島",
        stylePill: "小膠囊",
        styleDim: "膠囊加輕微變暗",
        styleCaption: "冇聲、唔會轉焦點，打字照常。動態島關咗就用膠囊代替。",
        shortSound: "短休息提示聲",
        longSound: "長休息提示聲",
        soundNone: "無",
        windChime: "風鈴",
        soundCaption: "休息開始時以「聲音」設定中嘅提示音量播一次。",
        waitTitle: "以下情況時等",
        waitMicrophone: "咪高峰使用緊",
        waitCamera: "相機使用緊",
        allowDuringMedia: "全螢幕影片同簡報期間休息",
        allowDuringMediaCaption: "關咗嘅話，休息會等影片或簡報完咗，30 秒後先顯示。倒數一直照常進行。",
        waitCaption: "到期嘅休息會喺之後 30 秒顯示，等幾耐都只會顯示一次。",
        lookAway: "望向遠處",
        restAway: "係時候休息耐啲",
        skip: "略過",
        snooze: "5 分鐘後",
        pauseHour: "暫停 1 小時",
        pauseTomorrow: "暫停到聽日",
        resume: "恢復休息提示",
        pausedUntilFormat: "暫停至 %@",
        nextBreakFormat: "距離下次休息 %@"
    )

    static let uk = BreakReminderStrings(
        pageTitle: "Нагадування про перерву",
        hubDescription: "Час від часу тихий відлік, щоб подивитися вдалину, а іноді й довша перерва.",
        enable: "Нагадувати про перерви",
        enableCaption: "Рахується лише час за Mac. Час поза ним вважається перервою.",
        shortBreak: "Коротка перерва",
        every: "Кожні",
        lookAwayFor: "Дивитися вдалину",
        longBreak: "Довга перерва",
        longCaption: "Довший відпочинок подалі від екрана. Замінює коротку перерву, що припадає на той самий час.",
        restFor: "Відпочивати",
        minutesFormat: "%d хв",
        secondsFormat: "%d с",
        style: "Показувати перерви",
        styleIsland: "У Dynamic Island",
        stylePill: "Маленькою плашкою",
        styleDim: "Плашка і м’яке затемнення",
        styleCaption: "Без звуку, фокус не змінюється, набір тексту триває. Без острова показується плашка.",
        shortSound: "Звук короткої перерви",
        longSound: "Звук довгої перерви",
        soundNone: "Немає",
        windChime: "Музика вітру",
        soundCaption: "Звучить один раз на початку перерви, з гучністю сповіщень із налаштувань звуку.",
        waitTitle: "Чекати, поки",
        waitMicrophone: "Використовується мікрофон",
        waitCamera: "Використовується камера",
        allowDuringMedia: "Перерви під час повноекранного відео та презентацій",
        allowDuringMediaCaption: "Якщо вимкнено, перерва чекає завершення відео чи презентації й з’являється через 30 секунд. Відлік триває в будь-якому разі.",
        waitCaption: "Перерва, що настала, з’явиться через 30 секунд після цього, і лише одна, скільки б вона не чекала.",
        lookAway: "Подивіться вдалину",
        restAway: "Час для довшої перерви",
        skip: "Пропустити",
        snooze: "Через 5 хв",
        pauseHour: "Пауза на 1 годину",
        pauseTomorrow: "Пауза до завтра",
        resume: "Відновити перерви",
        pausedUntilFormat: "Пауза до %@",
        nextBreakFormat: "Наступна перерва через %@"
    )
}
