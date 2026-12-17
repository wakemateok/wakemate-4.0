// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get stickCatalog => '条装咖啡';

  @override
  String get cupCatalog => '现调咖啡因饮料';

  @override
  String get stickSearch => '找品牌或口味';

  @override
  String get stickNoMatch => '没找到这款条装咖啡。';

  @override
  String get stickBasis => '每款都是同一个建议量的换算，不是加起来喝。请对照手上的包装。';

  @override
  String get stickActual => '你实际喝了几条？';

  @override
  String get stickActualHint => '例如 0.5、1 或 1.25 条';

  @override
  String get stickAmountError => '请填实际喝的条数，可填到小数点后两位。';

  @override
  String stickSpecs(String grams, String count, String mg) {
    return '$grams g × $count 条装 · 每条约 $mg mg';
  }

  @override
  String stickEquivalent(String amount) {
    return '约 $amount 条';
  }

  @override
  String studyStickSpecs(String grams, String mg, String year) {
    return '$grams g · 每包约 $mg mg（$year 年研究）';
  }

  @override
  String studyStickEquivalent(String amount) {
    return '约 $amount 包 · 仅供参考';
  }

  @override
  String stickCount(String amount) {
    return '$amount 条';
  }

  @override
  String get stickSavedPrecision => '记录的咖啡因量会四舍五入到整数 mg。';

  @override
  String get studyFirstTestSaved => '第一次测完了，结果已存好！';

  @override
  String get studyPvtWhen => '可在起床後 30 到 60 分钟测，一天最多三次。研究团队另有安排时，照安排做就好。';

  @override
  String get studyPvtWhy => '测试会记下你反应有多快，帮助了解你的清醒状态，作为给你建议的参考。';

  @override
  String get studyPrivacy => '隱私說明 Q&A';

  @override
  String get studyWhoQ => '谁能看我的记录？';

  @override
  String get studyWhoA => '谁能看资料，以研究同意书为准。不清楚的地方，可以先问研究团队再填。';

  @override
  String get studyWhyQ => '為什麼要記錄？';

  @override
  String get studyWhyA => 'App 用你的睡眠、清醒目标和咖啡因记录给建议。研究问卷另外了解你的照护工作、身体感受和睡眠。';

  @override
  String get studyWhatQ => '會記哪些資料？';

  @override
  String get studyWhatA =>
      '会记下你的基本资料、睡眠、喝过的咖啡因饮料、清醒目标和送出的测试结果。问卷还会问夜间照护、身体和心情。';

  @override
  String get studyMediaQ => '需要提供位置、照片或錄音嗎？';

  @override
  String get studyMediaA => '平常记录不用提供位置、照片、录音或聊天内容。回报问题要附截图时，记得遮住个人信息。';

  @override
  String get studyStopQ => '可以先不填或停止嗎？';

  @override
  String get studyStopA => '不填问卷也能用 App。想退出研究，或想知道交出去的资料怎麽处理，可以问研究团队。';

  @override
  String get studyContactQ => '有問題怎麼聯絡？';

  @override
  String get studyContactA => '你可以点首页的「问题回报」，或写信到下方邮箱。不要附密码或能认出病人身分的资料。';

  @override
  String get studyOK => '我了解了';

  @override
  String get studyTour => '首頁導覽';

  @override
  String get studyTourCalendar => '点日期，看那天的睡眠和咖啡因饮料记录。';

  @override
  String get studyTourAdd => '用「新增记录」记下睡眠、喝过的咖啡因饮料，或设置想保持清醒的时段。';

  @override
  String get studyTourDose => '看这天的建议：什麽时候喝、喝多少。';

  @override
  String get studyTourMenu => '打開左上角選單，就能找到三分鐘清醒度測驗。';

  @override
  String get studyNext => '下一步';

  @override
  String get studyDone => '完成';

  @override
  String get studySleepMissing => '昨晚的睡眠還沒記';

  @override
  String get studySleepNow => '現在填';

  @override
  String get studySleepLater => '下次再提醒';

  @override
  String get studySleepPrompt => '現在花約 30 秒，記下上床和起床時間。';

  @override
  String get studySleepHint =>
      '昨晚几点上床、几点起床？填大概时间就好，约 30 秒。跨日要填实际日期：11/19 上床、11/20 起床，就算在 11/20。半夜醒来或白天小睡（含打盹），可记在每日问卷。';

  @override
  String get studyWakeHint => '你几点需要保持清醒？例如下午陪人去复健。今天或之後的时段都能先设好。';

  @override
  String get studyDrinkHint =>
      '咖啡、茶、奶茶和能量饮料都可以记，也能补记。含量不清楚？选相近的咖啡因饮料和份量，再勾「份量不确定」。';

  @override
  String get studyManual => '自订咖啡因饮料时，看包装上的咖啡因含量。找不到 mg？选相近的类型估算，不用猜。';

  @override
  String get studyMgTitle => 'mg 是什麼？';

  @override
  String get studyMgBody =>
      'mg（毫克）指咖啡因的量，不是杯子大小。品牌和杯型都会影响含量。点「查看咖啡因饮料」看相当於几杯或几包。';

  @override
  String get studyDoseNote => '建议仅供参考，不是诊断。快睡了可以不喝；喝了再记实际份量。';

  @override
  String get studyBeforeForm => '初始问卷约 5 分钟，答案没有对错。现在不填也能用 App。';

  @override
  String get studySections => '各段會問什麼？';

  @override
  String get studySectionsBody =>
      '工作：你的班别、晚上怎麽照护。\n睡眠：回想题目里那段时间睡得怎麽样。\n身体：有哪里不舒服？\n心情：最近感觉怎麽样？';

  @override
  String get studyFormReturn => '离开问卷不会自动送出答案。';

  @override
  String get studyCare =>
      '昨晚有起来照护吗？大约几次？对方有比平常迷糊或难叫醒吗？照你看到的填就好，这不是诊断。担心的话，请联系家属或医疗人员。';

  @override
  String get studyPvt =>
      '找个不会被打扰的地方坐好，拿稳手机。看到提示再点，不要先按住。头晕或不舒服就停下来。不用每次开 App 都测，照研究团队的安排就好。';

  @override
  String get studyPvtResult => '毫秒数越小，这次反应越快。和自己以前的结果比就好。这不是诊断。';

  @override
  String get studyStreak => '你已经连续记了七天，谢谢你！';

  @override
  String get studyIssue => '问题是哪天、几点发生的？附截图前，记得遮住个人信息。';

  @override
  String get studyFutureSleep => '起床後才能记睡眠。请看看起床日期和时间有没有填错。';

  @override
  String get calendarWeek => '周';

  @override
  String get calendarMonth => '月';

  @override
  String get checklistComplete => '已全部完成';

  @override
  String stickUnitMg(Object mg) {
    return '每包约 $mg mg';
  }

  @override
  String stickSingleMg(Object mg) {
    return '每条约 $mg mg';
  }

  @override
  String get guideWelcomeTitle => '想提神，又怕睡不好？';

  @override
  String get guideWelcomeBody =>
      'WakeMate 会根据你的睡眠和咖啡因饮料记录，建议什么时候喝、喝多少。这些建议仅供参考。';

  @override
  String get guideDrinksTitle => '不只咖啡，茶也可以记';

  @override
  String get guideDrinksBody => '咖啡、茶、奶茶和能量饮料都可以记。选择咖啡因饮料和分量，再记下喝的时间。';

  @override
  String get guidePrivacyTitle => '为什麽要记这些？';

  @override
  String get guidePrivacyBody => '睡眠和咖啡因记录用来提供建议。研究问卷则帮助团队了解照顾工作和睡眠的关系。';

  @override
  String get guideStartTitle => '从昨晚的睡眠开始';

  @override
  String get guideStartBody => '先确认基本资料，再记昨晚的睡眠，最後设好今天想保持清醒的时段。';

  @override
  String get guideSkip => '略过';

  @override
  String get guideNext => '下一张';

  @override
  String get guideFinish => '开始使用 WakeMate';

  @override
  String get languageSettingsTitle => '语言设置';

  @override
  String get selectYourLanguage => '选择你要用的语言';

  @override
  String get caffeineIntake => '咖啡因摄取';

  @override
  String get sleepDuration => '睡眠时数';

  @override
  String get addRecord => '新增记录';

  @override
  String get caffeineIntakeToday => '今日咖啡因摄取';

  @override
  String get sleepDurationToday => '今日睡眠时数';

  @override
  String get unitMg => ' mg';

  @override
  String get unitHours => ' 小时';

  @override
  String get wakeTime => '清醒时段';

  @override
  String get sleepTime => '睡眠时段';

  @override
  String get caffeineLog => '咖啡因记录';

  @override
  String get inputHistory => '输入历史';

  @override
  String get calculateRecommendation => '计算推荐';

  @override
  String get recommendationHistory => '推荐记录';

  @override
  String get recommendationHistoryNotice => '仅供参考';

  @override
  String get dailyQuestionnaire => '每日问卷';

  @override
  String get personalSettings => '个人设置';

  @override
  String get alertnessTest => '清醒度测试';

  @override
  String get briefAlertnessTest => '清醒度测试（短版）';

  @override
  String get pvtbAlertnessTest => '三分钟清醒度测试';

  @override
  String get pvtGuideContinue => '继续';

  @override
  String get pvtGuideDetails => '测试内容与建议时间';

  @override
  String get pvtGuideTap => '看到绿色，马上按下！';

  @override
  String get pvtGuideWait => '按钮会在 1 到 4 秒后随机变绿。变绿就立刻点一下，不要提前按，也不要长按。';

  @override
  String get pvtGuideReady => '准备好了吗？';

  @override
  String get pvtGuideSit => '找个不会被打扰的地方坐好。';

  @override
  String get pvtGuideFocus => '拿稳手机，专心看着按钮。';

  @override
  String get pvtGuideStop => '头晕或不舒服时，请停止测试。';

  @override
  String get pvtGuideReview => '重新查看说明';

  @override
  String get pvtGuideInterrupted => '测试中断了，这次不会保存。请重新开始测试。';

  @override
  String get logout => '登出';

  @override
  String get userFallback => '用户';

  @override
  String get addData => '新增资料';

  @override
  String get targetWakePeriod => '目标清醒时段';

  @override
  String get actualSleepPeriod => '实际睡眠周期';

  @override
  String get addCaffeineRecord => '新增咖啡因记录';

  @override
  String get dailyQuestionnaireReminder => '每日问卷提醒';

  @override
  String get dailyQuestionnaireMessage => '记一下今天的状况吧。已经填过或想晚点填，可以先略过。';

  @override
  String get remindLater => '稍后提醒';

  @override
  String get skipToday => '今天先略过';

  @override
  String get questionnaireLoading => '问卷正在加载，等一下再试。';

  @override
  String get questionnaireNotConfigured => '问卷连结还没设好';

  @override
  String get openFailed => '无法打开链接';

  @override
  String get allInputHistory => '全部输入历史';

  @override
  String get allInputHistorySubtitle => '这里列出所有有效记录。你可以修改或删除旧记录。';

  @override
  String get historyLoading => '正在读取输入历史...';

  @override
  String get noInputRecords => '目前没有输入记录';

  @override
  String get noSleepRecords => '还没有睡眠记录';

  @override
  String get noWakeRecords => '还没设置清醒时段';

  @override
  String get noCaffeineRecords => '还没有咖啡因记录';

  @override
  String get startTime => '开始时间';

  @override
  String get endTime => '结束时间';

  @override
  String get drinkingTime => '喝的时间';

  @override
  String get drinkName => '咖啡因饮料名称';

  @override
  String get caffeineAmountMg => '咖啡因含量 mg';

  @override
  String get duration => '总时间';

  @override
  String get hours => '小时';

  @override
  String get minutes => '分钟';

  @override
  String get edit => '编辑';

  @override
  String get delete => '删除';

  @override
  String get save => '保存';

  @override
  String get cancel => '取消';

  @override
  String get confirmDelete => '确认删除';

  @override
  String get deleteConfirmMessage => '要删除这笔记录吗？删除後会重新计算。';

  @override
  String get chooseDateTime => '选择日期时间';

  @override
  String get dateTimeHelper => '也可以直接输入，例如 2026-06-23 19:30';

  @override
  String get invalidDateTimeFormat => '请照这个格式填：2026-06-23 19:30';

  @override
  String get endAfterStart => '结束时间要比开始时间晚';

  @override
  String get updated => '资料已更新';

  @override
  String get deleted => '资料已删除';

  @override
  String get updateFailed => '还没确认是否保存成功，请稍后再试。';

  @override
  String get deleteFailed => '还没确认是否删除，请稍后再试。';

  @override
  String get drinkNameRequired => '请填咖啡因饮料名称。';

  @override
  String get networkError => '网络错误';

  @override
  String get wakePageTitle => '设置目标清醒时段';

  @override
  String get wakeInstruction => '填入你想保持清醒或专心的时段，也可以先填之後的时段。';

  @override
  String get wakeSlot => '清醒时段';

  @override
  String get addWakeSlot => '新增时段';

  @override
  String get saveWakeSlots => '保存目标清醒时段';

  @override
  String get wakeSaveSuccess => '目标清醒时段已保存';

  @override
  String get wakeSavePartial => '有些清醒时段没存好';

  @override
  String get wakeSaveFailed => '清醒时段没存好';

  @override
  String get deleteOldRecordsWarning => '旧记录没删掉，新记录已尝试送出。请到「输入历史」看看，有重复再删。';

  @override
  String get sleepPageTitle => '新增实际睡眠周期';

  @override
  String get sleepInstruction => '填入你几点睡着、最後几点起床。';

  @override
  String get sleepStart => '入睡时间';

  @override
  String get sleepEnd => '起床时间';

  @override
  String get saveSleep => '保存睡眠周期';

  @override
  String get sleepTooLong => '一次最多记 48 小时的睡眠';

  @override
  String get sleepSaveSuccess => '睡眠周期已保存';

  @override
  String get sleepSaveFailed => '睡眠周期保存失败';

  @override
  String get recommendationTitle => '咖啡因推荐';

  @override
  String get calculatingRecommendation => '正在计算咖啡因推荐...';

  @override
  String get recommendationNote => '服务刚启动时可能会慢一点。';

  @override
  String get recommendationFetched => '推荐结果已更新';

  @override
  String get recommendationFailed => '推荐计算失败';

  @override
  String get noRecommendationTitle => '目前没有推荐结果';

  @override
  String get noRecommendationBody =>
      '先看看有没有存好实际睡眠和接下来的清醒时段。如果算出来你已经够清醒，也可能没有推荐。';

  @override
  String get retry => '重试';

  @override
  String get back => '返回';

  @override
  String get recommendationItem => '咖啡因推荐';

  @override
  String get recommendedTiming => '推荐时间';

  @override
  String get recommendedAmount => '推荐剂量';

  @override
  String get calculateAgain => '重新计算';

  @override
  String get noRecommendationsForDate => '这一天没有推荐结果';

  @override
  String get productCatalog => '商品清单';

  @override
  String get manualEstimate => '手动估算';

  @override
  String get chooseStore => '选择店家';

  @override
  String get chooseProduct => '选择商品';

  @override
  String get source => '资料来源';

  @override
  String get estimateCaffeine => '估算咖啡因';

  @override
  String get chooseDrinkType => '选咖啡因饮料类型';

  @override
  String get chooseAmount => '选择份量';

  @override
  String get strength => '浓淡';

  @override
  String get light => '较淡';

  @override
  String get normal => '一般';

  @override
  String get strong => '较浓';

  @override
  String get uncertainAmount => '份量不确定';

  @override
  String get uncertainAmountHelp => '容量或浓淡是估的？勾选这项就好。';

  @override
  String get otherDrink => '其他咖啡因饮料';

  @override
  String get manualInput => '手动输入';

  @override
  String get saveCaffeine => '保存咖啡因记录';

  @override
  String get caffeineSaveSuccess => '咖啡因记录已保存';

  @override
  String get caffeineSaveFailed => '咖啡因记录没存好，请稍后再试。';

  @override
  String get studyFutureIntake => '喝了咖啡因饮料才能记录，请确认饮用时间。';

  @override
  String get enterDrinkingTime => '请填你喝的时间';

  @override
  String get enterPositiveCaffeine => '请输入大于 0 的咖啡因含量';

  @override
  String get caffeineIntro => '可以选台大医院附近的商品，或自己估算咖啡因含量。';

  @override
  String get loginWelcome => '欢迎回来';

  @override
  String get loginTitle => '登录';

  @override
  String get loginSubtitle => '用邮箱和密码登入';

  @override
  String get passwordLabel => '密码';

  @override
  String get loginButton => '登录';

  @override
  String get loginMissingCredentials => '请填邮箱和密码。';

  @override
  String get loginSuccessPrefix => '登录成功';

  @override
  String get loginMissingUserId => '登入後没收到账号资料，请再试一次。';

  @override
  String get loginInvalidCredentials => '邮箱或密码不对。';

  @override
  String get loginFailedPrefix => '登录失败';

  @override
  String get serverUnknownError => '服务器出了点问题，请稍後再试。';

  @override
  String get serverInvalidResponse => '读不到服务器传回的资料，请再试一次。';

  @override
  String get serverConnectionError => '连不上服务器。';

  @override
  String get noAccountPrompt => '还没有账号？';

  @override
  String get registerLink => '在这里注册';

  @override
  String get registerPageTitle => '建立账号';

  @override
  String get registerTitle => '建立新账号';

  @override
  String get nameLabel => '姓名';

  @override
  String get registerButton => '注册';

  @override
  String get registerMissingFields => '还有栏位没填。';

  @override
  String get invalidEmailFormat => '请检查邮箱格式。';

  @override
  String get registerSuccessLogin => '注册成功，请登录。';

  @override
  String get registerEmailAlreadyRegistered => '这个邮箱已经注册过了。';

  @override
  String get registerFailedPrefix => '注册失败';

  @override
  String get bodySettingsTitle => '身体资讯';

  @override
  String get genderLabel => '性别';

  @override
  String get maleLabel => '男';

  @override
  String get femaleLabel => '女';

  @override
  String get ageLabel => '年龄';

  @override
  String get ageHint => '请输入年龄';

  @override
  String get ageRequired => '请填年龄。';

  @override
  String get invalidAge => '请检查年龄有没有填对。';

  @override
  String get heightLabel => '身高 (cm)';

  @override
  String get heightHint => '请输入身高';

  @override
  String get heightRequired => '请填身高。';

  @override
  String get invalidHeight => '请检查身高有没有填对。';

  @override
  String get weightLabel => '体重 (kg)';

  @override
  String get weightHint => '请输入体重';

  @override
  String get weightRequired => '请填体重。';

  @override
  String get invalidWeight => '请检查体重有没有填对。';

  @override
  String get bmiHint => 'BMI 会自动计算。';

  @override
  String get saving => '储存中...';

  @override
  String get saveSettings => '储存设定';

  @override
  String get settingsSaved => '设定已储存。';

  @override
  String get settingsSaveFailed => '储存设定失败';

  @override
  String get settingsLoadFailed => '载入资料失败';

  @override
  String get settingsLoadError => '暂时读不到资料';

  @override
  String get settingsServerUnavailable => '暂时连不上服务，请晚点再试，或联系研究团队。';

  @override
  String get settingsRequestTimeout => '等了太久还没收到回应。请检查网络再试一次。';

  @override
  String get completeRequiredFieldsAndGender => '请填完必填栏位，也要选性别。';

  @override
  String get welcomeTitle => '欢迎使用 WakeMate';

  @override
  String get welcomeBody => '记下你喝的咖啡因饮料、睡眠和清醒状态，看看咖啡因可能怎麽影响你的作息和精神。';

  @override
  String get welcomeFirstSteps => '先填基本资料，就能开始记咖啡因饮料、做清醒度测试。';

  @override
  String get baselineQuestionnaireTitle => '初始研究问卷';

  @override
  String get baselineQuestionnaireBody => '研究开始时填一次就好。填过了或现在不方便，可以先略过。';

  @override
  String get questionnaireReturnInstruction => '填完先送出，再点「返回」。';

  @override
  String get leaveQuestionnaire => '离开问卷？';

  @override
  String get unsentQuestionnaire => '还没送出就离开，刚填的答案可能会不见。';

  @override
  String get formExternalBlocked => '这里只能开这份问卷。';

  @override
  String get baselineQuestionnaireNotConfigured => '初始问卷连结还没设好，你可以先略过。';

  @override
  String get skipEnterApp => '略过并进入 App';

  @override
  String get linkNotConfiguredSuffix => '链接尚未设定。';

  @override
  String get unableToOpenPrefix => '无法开启';

  @override
  String get chineseBaselineQuestionnaire => '中文初始问卷';

  @override
  String get indonesianBaselineQuestionnaire => '印尼文初始问卷';

  @override
  String get chineseDailyQuestionnaire => '中文每日问卷';

  @override
  String get indonesianDailyQuestionnaire => '印尼文每日问卷';

  @override
  String get notificationCenterTitle => '通知';

  @override
  String get alertnessIntroTitle => '清醒度测试';

  @override
  String get alertnessIntroBody =>
      '测试共 6 次。画面会随机变色，看到提示就尽快按按钮。\n\nApp 会记下你的反应时间，帮助了解你现在有多清醒。准备好就点「开始测试」。';

  @override
  String get pvtbAlertnessIntroTitle => '三分钟清醒度测试（PVT-B）';

  @override
  String get pvtbAlertnessIntroBody =>
      '测试约 3 分钟。提示会随机出现，每次间隔 1 到 4 秒。看到提示就尽快按按钮。\n\nApp 会记下平均反应时间、超过 500 毫秒和太早按的次数，方便研究团队和短版测试及过去的研究比较。\n\n准备好就点「开始测试」。';

  @override
  String get alertnessTapToStart => '点击开始';

  @override
  String get alertnessWait => '请稍候...';

  @override
  String get alertnessTapNow => '现在点！';

  @override
  String get alertnessTooEarly => '按早了，再试一次。';

  @override
  String get alertnessNoResponse => '时间到了，这次没按到。';

  @override
  String get alertnessTrialPrefix => '第';

  @override
  String get alertnessTrialSuffix => '次';

  @override
  String get millisecondsUnit => '毫秒';

  @override
  String get alertnessTimeRemaining => '剩余时间';

  @override
  String get alertnessCompletedTrials => '完成次数';

  @override
  String get alertnessLapses => '反应超过 500 毫秒次数';

  @override
  String get alertnessFalseStarts => '太早按下次数';

  @override
  String get alertnessResultTitle => '测试结果';

  @override
  String get alertnessEachReactionTime => '每次反应时间：';

  @override
  String get alertnessAverageReactionTime => '平均反应时间';

  @override
  String get alertnessChooseKss => '你现在有多清醒？（KSS）';

  @override
  String get alertnessChooseKssHint => '请选择 KSS 分数';

  @override
  String get alertnessRetest => '重新测试';

  @override
  String get alertnessDoneClose => '完成并关闭';

  @override
  String get alertnessDataSent => '资料已送出。';

  @override
  String get alertnessSubmitFailedStatus => '送出失败，状态码：';

  @override
  String get alertnessNetworkSubmitFailed => '网络错误，无法送出资料。';

  @override
  String get tapHere => '点这里';

  @override
  String get startTest => '开始测试';

  @override
  String get kss1 => '极度清醒';

  @override
  String get kss2 => '非常清醒';

  @override
  String get kss3 => '清醒';

  @override
  String get kss4 => '还算清醒';

  @override
  String get kss5 => '不清醒也不想睡';

  @override
  String get kss6 => '开始有些困意';

  @override
  String get kss7 => '有点困，但不难保持清醒';

  @override
  String get kss8 => '有点困，需要花力气保持清醒';

  @override
  String get kss9 => '非常困，需要很努力保持清醒';

  @override
  String get notificationChannelName => 'WakeMate 提醒';

  @override
  String get notificationChannelDescription => 'WakeMate 咖啡因推荐与提醒通知';
}

/// The translations for Chinese, as used in Taiwan (`zh_TW`).
class AppLocalizationsZhTw extends AppLocalizationsZh {
  AppLocalizationsZhTw() : super('zh_TW');

  @override
  String get stickCatalog => '條裝咖啡';

  @override
  String get cupCatalog => '現調咖啡因飲料';

  @override
  String get stickSearch => '找品牌或口味';

  @override
  String get stickNoMatch => '沒找到這款條裝咖啡。';

  @override
  String get stickBasis => '每款都是同一個建議量的換算，不是加起來喝。請對照手上的包裝。';

  @override
  String get stickActual => '你實際喝了幾條？';

  @override
  String get stickActualHint => '例如 0.5、1 或 1.25 條';

  @override
  String get stickAmountError => '請填實際喝的條數，可填到小數點後兩位。';

  @override
  String stickSpecs(String grams, String count, String mg) {
    return '$grams g × $count 條裝 · 每條約 $mg mg';
  }

  @override
  String stickEquivalent(String amount) {
    return '約 $amount 條';
  }

  @override
  String studyStickSpecs(String grams, String mg, String year) {
    return '$grams g · 每包約 $mg mg（$year 年研究）';
  }

  @override
  String studyStickEquivalent(String amount) {
    return '約 $amount 包 · 僅供參考';
  }

  @override
  String stickCount(String amount) {
    return '$amount 條';
  }

  @override
  String get stickSavedPrecision => '紀錄的咖啡因量會四捨五入到整數 mg。';

  @override
  String get studyFirstTestSaved => '第一次測完了，結果已存好！';

  @override
  String get studyPvtWhen => '可在起床後 30 到 60 分鐘測，一天最多三次。研究團隊另有安排時，照安排做就好。';

  @override
  String get studyPvtWhy => '測試會記下你反應有多快，幫助了解你的清醒狀態，作為給你建議的參考。';

  @override
  String get studyPrivacy => '隱私說明 Q&A';

  @override
  String get studyWhoQ => '誰能看我的紀錄？';

  @override
  String get studyWhoA => '誰能看資料，以研究同意書為準。不清楚的地方，可以先問研究團隊再填。';

  @override
  String get studyWhyQ => '為什麼要記錄？';

  @override
  String get studyWhyA => 'App 用你的睡眠、清醒目標和咖啡因紀錄給建議。研究問卷另外了解你的照護工作、身體感受和睡眠。';

  @override
  String get studyWhatQ => '會記哪些資料？';

  @override
  String get studyWhatA =>
      '會記下你的基本資料、睡眠、喝過的咖啡因飲料、清醒目標和送出的測試結果。問卷還會問夜間照護、身體和心情。';

  @override
  String get studyMediaQ => '需要提供位置、照片或錄音嗎？';

  @override
  String get studyMediaA => '平常記錄不用提供位置、照片、錄音或聊天內容。回報問題要附截圖時，記得遮住個資。';

  @override
  String get studyStopQ => '可以先不填或停止嗎？';

  @override
  String get studyStopA => '不填問卷也能用 App。想退出研究，或想知道交出去的資料怎麼處理，可以問研究團隊。';

  @override
  String get studyContactQ => '有問題怎麼聯絡？';

  @override
  String get studyContactA => '你可以點首頁的「問題回報」，或寫信到下方信箱。不要附密碼或能認出病人身分的資料。';

  @override
  String get studyOK => '我了解了';

  @override
  String get studyTour => '首頁導覽';

  @override
  String get studyTourCalendar => '點日期，看那天的睡眠和咖啡因飲料紀錄。';

  @override
  String get studyTourAdd => '用「新增紀錄」記下睡眠、喝過的咖啡因飲料，或設定想保持清醒的時段。';

  @override
  String get studyTourDose => '看這天的建議：什麼時候喝、喝多少。';

  @override
  String get studyTourMenu => '打開左上角選單，就能找到三分鐘清醒度測驗。';

  @override
  String get studyNext => '下一步';

  @override
  String get studyDone => '完成';

  @override
  String get studySleepMissing => '昨晚的睡眠還沒記';

  @override
  String get studySleepNow => '現在填';

  @override
  String get studySleepLater => '下次再提醒';

  @override
  String get studySleepPrompt => '現在花約 30 秒，記下上床和起床時間。';

  @override
  String get studySleepHint =>
      '昨晚幾點上床、幾點起床？填大概時間就好，約 30 秒。跨日要填實際日期：11/19 上床、11/20 起床，就算在 11/20。半夜醒來或白天小睡（含打盹），可記在每日問卷。';

  @override
  String get studyWakeHint => '你幾點需要保持清醒？例如下午陪人去復健。今天或之後的時段都能先設好。';

  @override
  String get studyDrinkHint =>
      '咖啡、茶、奶茶和能量飲料都可以記，也能補記。含量不清楚？選相近的咖啡因飲料和份量，再勾「份量不確定」。';

  @override
  String get studyManual => '自訂咖啡因飲料時，看包裝上的咖啡因含量。找不到 mg？選相近的類型估算，不用猜。';

  @override
  String get studyMgTitle => 'mg 是什麼？';

  @override
  String get studyMgBody =>
      'mg（毫克）指咖啡因的量，不是杯子大小。品牌和杯型都會影響含量。點「查看咖啡因飲料」看相當於幾杯或幾包。';

  @override
  String get studyDoseNote => '建議僅供參考，不是診斷。快睡了可以不喝；喝了再記實際份量。';

  @override
  String get studyBeforeForm => '初始問卷約 5 分鐘，答案沒有對錯。現在不填也能用 App。';

  @override
  String get studySections => '各段會問什麼？';

  @override
  String get studySectionsBody =>
      '工作：你的班別、晚上怎麼照護。\n睡眠：回想題目裡那段時間睡得怎麼樣。\n身體：有哪裡不舒服？\n心情：最近感覺怎麼樣？';

  @override
  String get studyFormReturn => '離開問卷不會自動送出答案。';

  @override
  String get studyCare =>
      '昨晚有起來照護嗎？大約幾次？對方有比平常迷糊或難叫醒嗎？照你看到的填就好，這不是診斷。擔心的話，請聯絡家屬或醫療人員。';

  @override
  String get studyPvt =>
      '找個不會被打擾的地方坐好，拿穩手機。看到提示再點，不要先按住。頭暈或不舒服就停下來。不用每次開 App 都測，照研究團隊的安排就好。';

  @override
  String get studyPvtResult => '毫秒數越小，這次反應越快。和自己以前的結果比就好。這不是診斷。';

  @override
  String get studyStreak => '你已經連續記了七天，謝謝你！';

  @override
  String get studyIssue => '問題是哪天、幾點發生的？附截圖前，記得遮住個資。';

  @override
  String get studyFutureSleep => '起床後才能記睡眠。請看看起床日期和時間有沒有填錯。';

  @override
  String get calendarWeek => '週';

  @override
  String get calendarMonth => '月';

  @override
  String get checklistComplete => '已全部完成';

  @override
  String stickUnitMg(Object mg) {
    return '每包約 $mg mg';
  }

  @override
  String stickSingleMg(Object mg) {
    return '每條約 $mg mg';
  }

  @override
  String get guideWelcomeTitle => '想提神，又怕睡不好？';

  @override
  String get guideWelcomeBody =>
      'WakeMate 會根據你的睡眠和咖啡因飲料紀錄，建議什麼時候喝、喝多少。這些建議僅供參考。';

  @override
  String get guideDrinksTitle => '不只咖啡，茶也可以記';

  @override
  String get guideDrinksBody => '咖啡、茶、奶茶和能量飲料都可以記。選擇咖啡因飲料和份量，再記下喝的時間。';

  @override
  String get guidePrivacyTitle => '為什麼要記這些？';

  @override
  String get guidePrivacyBody => '睡眠和咖啡因紀錄用來提供建議。研究問卷則幫助團隊了解照顧工作和睡眠的關係。';

  @override
  String get guideStartTitle => '從昨晚的睡眠開始';

  @override
  String get guideStartBody => '先確認基本資料，再記昨晚的睡眠，最後設好今天想保持清醒的時段。';

  @override
  String get guideSkip => '略過';

  @override
  String get guideNext => '下一張';

  @override
  String get guideFinish => '開始使用 WakeMate';

  @override
  String get languageSettingsTitle => '語言設定';

  @override
  String get selectYourLanguage => '選擇你要用的語言';

  @override
  String get caffeineIntake => '咖啡因攝取';

  @override
  String get sleepDuration => '睡眠時數';

  @override
  String get addRecord => '新增紀錄';

  @override
  String get caffeineIntakeToday => '今日咖啡因攝取';

  @override
  String get sleepDurationToday => '今日睡眠時數';

  @override
  String get unitMg => ' mg';

  @override
  String get unitHours => ' 小時';

  @override
  String get wakeTime => '清醒時段';

  @override
  String get sleepTime => '睡眠時段';

  @override
  String get caffeineLog => '咖啡因紀錄';

  @override
  String get inputHistory => '輸入歷史';

  @override
  String get calculateRecommendation => '計算推薦';

  @override
  String get recommendationHistory => '推薦紀錄';

  @override
  String get recommendationHistoryNotice => '僅供參考';

  @override
  String get dailyQuestionnaire => '每日問卷';

  @override
  String get personalSettings => '個人設定';

  @override
  String get alertnessTest => '清醒度測試';

  @override
  String get briefAlertnessTest => '清醒度測試（短版）';

  @override
  String get pvtbAlertnessTest => '三分鐘清醒度測試';

  @override
  String get pvtGuideContinue => '繼續';

  @override
  String get pvtGuideDetails => '測試內容與建議時間';

  @override
  String get pvtGuideTap => '看到綠色，馬上按下！';

  @override
  String get pvtGuideWait => '按鈕會在 1 到 4 秒後隨機變綠。變綠就立刻點一下，不要提前按，也不要長按。';

  @override
  String get pvtGuideReady => '準備好了嗎？';

  @override
  String get pvtGuideSit => '找個不會被打擾的地方坐好。';

  @override
  String get pvtGuideFocus => '拿穩手機，專心看著按鈕。';

  @override
  String get pvtGuideStop => '頭暈或不舒服時，請停止測試。';

  @override
  String get pvtGuideReview => '重新查看說明';

  @override
  String get pvtGuideInterrupted => '測試中斷了，這次不會儲存。請重新開始測試。';

  @override
  String get logout => '登出';

  @override
  String get userFallback => '用戶';

  @override
  String get addData => '新增資料';

  @override
  String get targetWakePeriod => '目標清醒時段';

  @override
  String get actualSleepPeriod => '實際睡眠週期';

  @override
  String get addCaffeineRecord => '新增咖啡因紀錄';

  @override
  String get dailyQuestionnaireReminder => '每日問卷提醒';

  @override
  String get dailyQuestionnaireMessage => '記一下今天的狀況吧。已經填過或想晚點填，可以先略過。';

  @override
  String get remindLater => '稍後提醒';

  @override
  String get skipToday => '今天先略過';

  @override
  String get questionnaireLoading => '問卷正在載入，等一下再試。';

  @override
  String get questionnaireNotConfigured => '問卷連結還沒設好';

  @override
  String get openFailed => '無法開啟連結';

  @override
  String get allInputHistory => '全部輸入歷史';

  @override
  String get allInputHistorySubtitle => '這裡列出所有有效紀錄。你可以修改或刪除舊紀錄。';

  @override
  String get historyLoading => '正在讀取輸入歷史...';

  @override
  String get noInputRecords => '目前沒有輸入紀錄';

  @override
  String get noSleepRecords => '還沒有睡眠紀錄';

  @override
  String get noWakeRecords => '還沒設定清醒時段';

  @override
  String get noCaffeineRecords => '還沒有咖啡因紀錄';

  @override
  String get startTime => '開始時間';

  @override
  String get endTime => '結束時間';

  @override
  String get drinkingTime => '喝的時間';

  @override
  String get drinkName => '咖啡因飲料名稱';

  @override
  String get caffeineAmountMg => '咖啡因含量 mg';

  @override
  String get duration => '總時間';

  @override
  String get hours => '小時';

  @override
  String get minutes => '分鐘';

  @override
  String get edit => '編輯';

  @override
  String get delete => '刪除';

  @override
  String get save => '儲存';

  @override
  String get cancel => '取消';

  @override
  String get confirmDelete => '確認刪除';

  @override
  String get deleteConfirmMessage => '要刪除這筆紀錄嗎？刪除後會重新計算。';

  @override
  String get chooseDateTime => '選擇日期時間';

  @override
  String get dateTimeHelper => '也可以直接輸入，例如 2026-06-23 19:30';

  @override
  String get invalidDateTimeFormat => '請照這個格式填：2026-06-23 19:30';

  @override
  String get endAfterStart => '結束時間要比開始時間晚';

  @override
  String get updated => '資料已更新';

  @override
  String get deleted => '資料已刪除';

  @override
  String get updateFailed => '還沒確認是否存好，請稍後再試。';

  @override
  String get deleteFailed => '還沒確認是否刪除，請稍後再試。';

  @override
  String get drinkNameRequired => '請填咖啡因飲料名稱。';

  @override
  String get networkError => '網路錯誤';

  @override
  String get wakePageTitle => '設定目標清醒時段';

  @override
  String get wakeInstruction => '填入你想保持清醒或專心的時段，也可以先填之後的時段。';

  @override
  String get wakeSlot => '清醒時段';

  @override
  String get addWakeSlot => '新增時段';

  @override
  String get saveWakeSlots => '儲存目標清醒時段';

  @override
  String get wakeSaveSuccess => '目標清醒時段已儲存';

  @override
  String get wakeSavePartial => '有些清醒時段沒存好';

  @override
  String get wakeSaveFailed => '清醒時段沒存好';

  @override
  String get deleteOldRecordsWarning => '舊紀錄沒刪掉，新紀錄已嘗試送出。請到「輸入歷史」看看，有重複再刪。';

  @override
  String get sleepPageTitle => '新增實際睡眠週期';

  @override
  String get sleepInstruction => '填入你幾點睡著、最後幾點起床。';

  @override
  String get sleepStart => '入睡時間';

  @override
  String get sleepEnd => '起床時間';

  @override
  String get saveSleep => '儲存睡眠週期';

  @override
  String get sleepTooLong => '一次最多記 48 小時的睡眠';

  @override
  String get sleepSaveSuccess => '睡眠週期已儲存';

  @override
  String get sleepSaveFailed => '睡眠週期儲存失敗';

  @override
  String get recommendationTitle => '咖啡因推薦';

  @override
  String get calculatingRecommendation => '正在計算咖啡因推薦...';

  @override
  String get recommendationNote => '服務剛啟動時可能會慢一點。';

  @override
  String get recommendationFetched => '推薦結果已更新';

  @override
  String get recommendationFailed => '推薦計算失敗';

  @override
  String get noRecommendationTitle => '目前沒有推薦結果';

  @override
  String get noRecommendationBody =>
      '先看看有沒有存好實際睡眠和接下來的清醒時段。如果算出來你已經夠清醒，也可能沒有推薦。';

  @override
  String get retry => '重試';

  @override
  String get back => '返回';

  @override
  String get recommendationItem => '咖啡因推薦';

  @override
  String get recommendedTiming => '推薦時間';

  @override
  String get recommendedAmount => '推薦劑量';

  @override
  String get calculateAgain => '重新計算';

  @override
  String get noRecommendationsForDate => '這一天沒有推薦結果';

  @override
  String get productCatalog => '商品清單';

  @override
  String get manualEstimate => '手動估算';

  @override
  String get chooseStore => '選擇店家';

  @override
  String get chooseProduct => '選擇商品';

  @override
  String get source => '資料來源';

  @override
  String get estimateCaffeine => '估算咖啡因';

  @override
  String get chooseDrinkType => '選咖啡因飲料類型';

  @override
  String get chooseAmount => '選擇份量';

  @override
  String get strength => '濃淡';

  @override
  String get light => '較淡';

  @override
  String get normal => '一般';

  @override
  String get strong => '較濃';

  @override
  String get uncertainAmount => '份量不確定';

  @override
  String get uncertainAmountHelp => '容量或濃淡是估的？勾選這項就好。';

  @override
  String get otherDrink => '其他咖啡因飲料';

  @override
  String get manualInput => '手動輸入';

  @override
  String get saveCaffeine => '儲存咖啡因紀錄';

  @override
  String get caffeineSaveSuccess => '咖啡因紀錄已儲存';

  @override
  String get caffeineSaveFailed => '咖啡因紀錄沒存好，請稍後再試。';

  @override
  String get studyFutureIntake => '喝了咖啡因飲料才能記錄，請確認飲用時間。';

  @override
  String get enterDrinkingTime => '請填你喝的時間';

  @override
  String get enterPositiveCaffeine => '請輸入大於 0 的咖啡因含量';

  @override
  String get caffeineIntro => '可以選台大醫院附近的商品，或自己估算咖啡因含量。';

  @override
  String get loginWelcome => '歡迎回來';

  @override
  String get loginTitle => '登入';

  @override
  String get loginSubtitle => '用信箱和密碼登入';

  @override
  String get passwordLabel => '密碼';

  @override
  String get loginButton => '登入';

  @override
  String get loginMissingCredentials => '請填信箱和密碼。';

  @override
  String get loginSuccessPrefix => '登入成功';

  @override
  String get loginMissingUserId => '登入後沒收到帳號資料，請再試一次。';

  @override
  String get loginInvalidCredentials => '信箱或密碼不對。';

  @override
  String get loginFailedPrefix => '登入失敗';

  @override
  String get serverUnknownError => '伺服器出了點問題，請稍後再試。';

  @override
  String get serverInvalidResponse => '讀不到伺服器傳回的資料，請再試一次。';

  @override
  String get serverConnectionError => '連不上伺服器。';

  @override
  String get noAccountPrompt => '還沒有帳號？';

  @override
  String get registerLink => '在這裡註冊';

  @override
  String get registerPageTitle => '建立帳號';

  @override
  String get registerTitle => '建立新帳號';

  @override
  String get nameLabel => '姓名';

  @override
  String get registerButton => '註冊';

  @override
  String get registerMissingFields => '還有欄位沒填。';

  @override
  String get invalidEmailFormat => '請檢查信箱格式。';

  @override
  String get registerSuccessLogin => '註冊成功，請登入。';

  @override
  String get registerEmailAlreadyRegistered => '這個信箱已經註冊過了。';

  @override
  String get registerFailedPrefix => '註冊失敗';

  @override
  String get bodySettingsTitle => '身體資訊';

  @override
  String get genderLabel => '性別';

  @override
  String get maleLabel => '男';

  @override
  String get femaleLabel => '女';

  @override
  String get ageLabel => '年齡';

  @override
  String get ageHint => '請輸入年齡';

  @override
  String get ageRequired => '請填年齡。';

  @override
  String get invalidAge => '請檢查年齡有沒有填對。';

  @override
  String get heightLabel => '身高 (cm)';

  @override
  String get heightHint => '請輸入身高';

  @override
  String get heightRequired => '請填身高。';

  @override
  String get invalidHeight => '請檢查身高有沒有填對。';

  @override
  String get weightLabel => '體重 (kg)';

  @override
  String get weightHint => '請輸入體重';

  @override
  String get weightRequired => '請填體重。';

  @override
  String get invalidWeight => '請檢查體重有沒有填對。';

  @override
  String get bmiHint => 'BMI 會自動計算。';

  @override
  String get saving => '儲存中...';

  @override
  String get saveSettings => '儲存設定';

  @override
  String get settingsSaved => '設定已儲存。';

  @override
  String get settingsSaveFailed => '儲存設定失敗';

  @override
  String get settingsLoadFailed => '載入資料失敗';

  @override
  String get settingsLoadError => '暫時讀不到資料';

  @override
  String get settingsServerUnavailable => '暫時連不上服務，請晚點再試，或聯絡研究團隊。';

  @override
  String get settingsRequestTimeout => '等了太久還沒收到回應。請檢查網路再試一次。';

  @override
  String get completeRequiredFieldsAndGender => '請填完必填欄位，也要選性別。';

  @override
  String get welcomeTitle => '歡迎使用 WakeMate';

  @override
  String get welcomeBody => '記下你喝的咖啡因飲料、睡眠和清醒狀態，看看咖啡因可能怎麼影響你的作息和精神。';

  @override
  String get welcomeFirstSteps => '先填基本資料，就能開始記咖啡因飲料、做清醒度測試。';

  @override
  String get baselineQuestionnaireTitle => '初始研究問卷';

  @override
  String get baselineQuestionnaireBody => '研究開始時填一次就好。填過了或現在不方便，可以先略過。';

  @override
  String get questionnaireReturnInstruction => '填完先送出，再點「返回」。';

  @override
  String get leaveQuestionnaire => '離開問卷？';

  @override
  String get unsentQuestionnaire => '還沒送出就離開，剛填的答案可能會不見。';

  @override
  String get formExternalBlocked => '這裡只能開這份問卷。';

  @override
  String get baselineQuestionnaireNotConfigured => '初始問卷連結還沒設好，你可以先略過。';

  @override
  String get skipEnterApp => '略過並進入 App';

  @override
  String get linkNotConfiguredSuffix => '連結尚未設定。';

  @override
  String get unableToOpenPrefix => '無法開啟';

  @override
  String get chineseBaselineQuestionnaire => '中文初始問卷';

  @override
  String get indonesianBaselineQuestionnaire => '印尼文初始問卷';

  @override
  String get chineseDailyQuestionnaire => '中文每日問卷';

  @override
  String get indonesianDailyQuestionnaire => '印尼文每日問卷';

  @override
  String get notificationCenterTitle => '通知';

  @override
  String get alertnessIntroTitle => '清醒度測試';

  @override
  String get alertnessIntroBody =>
      '測試共 6 次。畫面會隨機變色，看到提示就盡快按按鈕。\n\nApp 會記下你的反應時間，幫助了解你現在有多清醒。準備好就點「開始測試」。';

  @override
  String get pvtbAlertnessIntroTitle => '三分鐘清醒度測試（PVT-B）';

  @override
  String get pvtbAlertnessIntroBody =>
      '測試約 3 分鐘。提示會隨機出現，每次間隔 1 到 4 秒。看到提示就盡快按按鈕。\n\nApp 會記下平均反應時間、超過 500 毫秒和太早按的次數，方便研究團隊和短版測試及過去的研究比較。\n\n準備好就點「開始測試」。';

  @override
  String get alertnessTapToStart => '點擊開始';

  @override
  String get alertnessWait => '請稍候...';

  @override
  String get alertnessTapNow => '現在點！';

  @override
  String get alertnessTooEarly => '按早了，再試一次。';

  @override
  String get alertnessNoResponse => '時間到了，這次沒按到。';

  @override
  String get alertnessTrialPrefix => '第';

  @override
  String get alertnessTrialSuffix => '次';

  @override
  String get millisecondsUnit => '毫秒';

  @override
  String get alertnessTimeRemaining => '剩餘時間';

  @override
  String get alertnessCompletedTrials => '完成次數';

  @override
  String get alertnessLapses => '反應超過 500 毫秒次數';

  @override
  String get alertnessFalseStarts => '太早按下次數';

  @override
  String get alertnessResultTitle => '測試結果';

  @override
  String get alertnessEachReactionTime => '每次反應時間：';

  @override
  String get alertnessAverageReactionTime => '平均反應時間';

  @override
  String get alertnessChooseKss => '你現在有多清醒？（KSS）';

  @override
  String get alertnessChooseKssHint => '請選擇 KSS 分數';

  @override
  String get alertnessRetest => '重新測試';

  @override
  String get alertnessDoneClose => '完成並關閉';

  @override
  String get alertnessDataSent => '資料已送出。';

  @override
  String get alertnessSubmitFailedStatus => '送出失敗，狀態碼：';

  @override
  String get alertnessNetworkSubmitFailed => '網路錯誤，無法送出資料。';

  @override
  String get tapHere => '點這裡';

  @override
  String get startTest => '開始測試';

  @override
  String get kss1 => '極度清醒';

  @override
  String get kss2 => '非常清醒';

  @override
  String get kss3 => '清醒';

  @override
  String get kss4 => '還算清醒';

  @override
  String get kss5 => '不清醒也不想睡';

  @override
  String get kss6 => '開始有些睏意';

  @override
  String get kss7 => '有點睏，但不難保持清醒';

  @override
  String get kss8 => '有點睏，需要花力氣保持清醒';

  @override
  String get kss9 => '非常睏，需要很努力保持清醒';

  @override
  String get notificationChannelName => 'WakeMate 提醒';

  @override
  String get notificationChannelDescription => 'WakeMate 咖啡因推薦與提醒通知';
}
