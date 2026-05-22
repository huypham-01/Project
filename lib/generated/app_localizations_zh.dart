// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get language => '语言';

  @override
  String get home_retry => '重试';

  @override
  String get home_no_dashboard_data => '无仪表板数据';

  @override
  String get home_kpi_points => 'KPI 分数';

  @override
  String get home_status_done => '已完成';

  @override
  String get home_status_overdue => '已逾期';

  @override
  String get home_status_not_started => '未开始';

  @override
  String get home_status_total => '总数';

  @override
  String get home_filters => '筛选';

  @override
  String get home_project => '项目';

  @override
  String get home_month => '月份';

  @override
  String get home_all_projects => '所有项目';

  @override
  String get home_select_project => '选择项目';

  @override
  String get home_show_all_projects => '显示所有项目';

  @override
  String get home_select_month => '选择月份';

  @override
  String get home_show_all_months => '显示所有月份';

  @override
  String get month_january => '一月';

  @override
  String get month_february => '二月';

  @override
  String get month_march => '三月';

  @override
  String get month_april => '四月';

  @override
  String get month_may => '五月';

  @override
  String get month_june => '六月';

  @override
  String get month_july => '七月';

  @override
  String get month_august => '八月';

  @override
  String get month_september => '九月';

  @override
  String get month_october => '十月';

  @override
  String get month_november => '十一月';

  @override
  String get month_december => '十二月';

  @override
  String get home_project_distribution => '项目分布';

  @override
  String get common_total => '总计';

  @override
  String get home_completion_status => '完成状态';

  @override
  String get home_done => '已完成';

  @override
  String get home_pending_overdue => '待办 + 逾期';

  @override
  String get home_points_history => '分数历史';

  @override
  String get home_no_history => '暂无历史记录';

  @override
  String get home_total_points => '总分数';

  @override
  String get common_all => '全部';

  @override
  String get project_title_workspaces => '工作区';

  @override
  String get project_search_hint => '搜索项目...';

  @override
  String get project_section_starred => '星标';

  @override
  String get project_section_recent => '最近查看';

  @override
  String get project_section_all => '所有项目';

  @override
  String get project_empty_no_projects => '未找到项目';

  @override
  String get project_empty_no_starred => '无星标项目';

  @override
  String get project_empty_no_recent => '无最近查看项目';

  @override
  String get project_action_create => '创建项目';

  @override
  String get project_create_title => '创建工作区';

  @override
  String get project_create_success => '工作区创建成功';

  @override
  String get project_field_name => '名称 *';

  @override
  String get project_field_key => '键 *';

  @override
  String get project_field_type => '类型';

  @override
  String get project_field_lead => '负责人';

  @override
  String get project_field_members => '成员';

  @override
  String get project_field_status => '状态';

  @override
  String get project_hint_name => '例如：Support';

  @override
  String get project_hint_key => '例如：SUP';

  @override
  String get project_select_type => '选择类型';

  @override
  String get project_select_status => '选择状态';

  @override
  String get project_select_department => '部门';

  @override
  String get project_select_lead => '选择负责人';

  @override
  String get project_select_members => '选择成员';

  @override
  String get project_add_member => '添加成员';

  @override
  String get common_create => '创建';

  @override
  String get common_done => '完成';

  @override
  String get common_unknown_error => '未知错误';

  @override
  String get all_work_title => '所有工作';

  @override
  String get task_filter_status => '状态';

  @override
  String get task_filter_status_title => '按状态筛选';

  @override
  String get task_filter_date_title => '按日期筛选';

  @override
  String get task_clear_filters => '清除筛选';

  @override
  String get task_empty_title => '未找到任务';

  @override
  String get task_no_start_date => '无开始日期';

  @override
  String get task_no_due_date => '无截止日期';

  @override
  String get task_unassigned => '未分配';

  @override
  String get task_status_done => '已完成';

  @override
  String get task_status_in_progress => '进行中';

  @override
  String get task_status_in_review => '审核中';

  @override
  String get task_status_todo => '待办';

  @override
  String get common_clear => '清除';

  @override
  String get notification_title => '通知';

  @override
  String get notification_empty_title => '暂无通知';

  @override
  String get notification_task_assigned => '任务已分配';

  @override
  String get notification_task_completed => '任务已完成';

  @override
  String get notification_comment_added => '新评论';

  @override
  String get notification_system => '系统';

  @override
  String time_minutes_ago(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 分钟前',
      one: '$count 分钟前',
    );
    return '$_temp0';
  }

  @override
  String time_hours_ago(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 小时前',
      one: '$count 小时前',
    );
    return '$_temp0';
  }

  @override
  String time_days_ago(int count) {
    return '$count天前';
  }

  @override
  String get settings_title => '设置';

  @override
  String get settings_section_account => '账户';

  @override
  String get settings_section_system => '系统';

  @override
  String get settings_change_password => '修改密码';

  @override
  String get settings_logout => '退出登录';

  @override
  String get settings_language => '语言';

  @override
  String get settings_select_language => '选择语言';

  @override
  String get language_english => 'English';

  @override
  String get language_vietnamese => 'Vietnamese';

  @override
  String get language_chinese_simplified => 'Chinese (Simplified)';

  @override
  String get language_chinese_traditional => 'Chinese (Traditional)';

  @override
  String get change_password_title => '修改密码';

  @override
  String get change_password_old_label => '旧密码';

  @override
  String get change_password_new_label => '新密码';

  @override
  String get change_password_confirm_label => '确认新密码';

  @override
  String get change_password_submit => '更新密码';

  @override
  String get change_password_success => '密码修改成功';

  @override
  String get change_password_error_old_required => '请输入旧密码';

  @override
  String get change_password_error_new_required => '请输入新密码';

  @override
  String get change_password_error_min_length => '密码至少6个字符';

  @override
  String get change_password_error_not_match => '两次输入的密码不一致';

  @override
  String get nav_home => '首页';

  @override
  String get nav_workspaces => '工作区';

  @override
  String get nav_all_work => '所有工作';

  @override
  String get nav_notification => '通知';

  @override
  String get completed_tasks => '已完成';

  @override
  String get updated_tasks => '已更新';

  @override
  String get created_tasks => '已创建';

  @override
  String get due_tasks => '即将到期';

  @override
  String get last_7_days => '过去7天';

  @override
  String get next_7_days => '未来7天';

  @override
  String get status_overview => '状态概览';

  @override
  String get status_overview_desc => '工作项快照。';

  @override
  String get total_work_items => '工作项总数';

  @override
  String get recent_activity => '最近活动';

  @override
  String get recent_activity_desc => '工作区最新更新。';

  @override
  String get time_today => '今天';

  @override
  String get time_yesterday => '昨天';

  @override
  String time_weeks_ago(int count) {
    return '$count周前';
  }

  @override
  String time_months_ago(int count) {
    return '$count个月前';
  }

  @override
  String time_years_ago(int count) {
    return '$count年前';
  }

  @override
  String get tab_summary => '概览';

  @override
  String get tab_list => '列表';

  @override
  String get tab_board => '看板';

  @override
  String get tab_calendar => '日历';

  @override
  String get task_create_failed => '创建任务失败';

  @override
  String get permission_task_denied => '您无权查看此任务。';

  @override
  String get task_update_status_failed => '更新状态失败';

  @override
  String get list_task_title => '任务列表';

  @override
  String list_task_total(Object count) {
    return '总数：$count';
  }

  @override
  String get empty_work_title => '暂无工作！';

  @override
  String get empty_work_description => '创建一项工作开始吧。';

  @override
  String get today => '今天';

  @override
  String get calendar_empty_title => '暂无任务';

  @override
  String get calendar_empty_description => '当天没有到期的工作项目';

  @override
  String get taskNotFound => '任务未找到';

  @override
  String get updateFailureStatus => '更新状态失败';

  @override
  String get errorPickingImage => '选择图片时出错';

  @override
  String get cannotSelectFile => '无法选择文件';

  @override
  String get selectAssignees => '选择执行人';

  @override
  String get selectReporter => '选择报告人';

  @override
  String get deleteTask => '删除任务';

  @override
  String confirmDeleteTask(Object taskKey) {
    return '确定要删除任务 \"$taskKey\" 吗？此操作无法撤销。';
  }

  @override
  String get deleteAttachmentTitle => '删除附件？';

  @override
  String confirmDeleteAttachment(Object filename) {
    return '确定要删除 \"$filename\" 吗？';
  }

  @override
  String get deleteCommentTitle => '删除评论？';

  @override
  String get confirmDeleteComment => '确定要删除这条评论吗？';

  @override
  String get setDate => '设置日期';

  @override
  String get noAttachmentsYet => '暂无附件';

  @override
  String get childWorkItems => '子工作项';

  @override
  String get noChildTasksYet => '暂无子任务';

  @override
  String get commentsTab => '评论';

  @override
  String get historyTab => '历史记录';

  @override
  String get addCommentHint => '添加评论…';

  @override
  String get commentButton => '评论';

  @override
  String get noCommentsYet => '暂无评论';

  @override
  String get beFirstToComment => '来发表第一条评论吧！';

  @override
  String get noHistory => '暂无历史记录';

  @override
  String get descriptionSection => '描述';

  @override
  String get addDescriptionHint => '添加描述…';

  @override
  String get assigneeSection => '执行人';

  @override
  String get reporterSection => '报告人';

  @override
  String get startDateLabel => '开始日期';

  @override
  String get dueDateLabel => '截止日期';

  @override
  String get attachmentsSection => '附件';

  @override
  String get replyAction => '回复';

  @override
  String get writeReplyHint => '写回复…';

  @override
  String get downloadAction => '下载';

  @override
  String get deleteAction => '删除';

  @override
  String get cancelAction => '取消';

  @override
  String get addAction => '添加';

  @override
  String get noUsers => '暂无用户';

  @override
  String get addAttachment => '添加附件';

  @override
  String get chooseImage => '选择图片';

  @override
  String get selectImageFromGallery => '从相册选择图片';

  @override
  String get chooseFile => '选择文件';

  @override
  String get supportedFileTypes => '支持 PDF、DOC、TXT、XLS 文件';

  @override
  String get priority => '优先级';

  @override
  String get issueType => '问题类型';

  @override
  String get issueTypeDescription => '根据当前工作类型的流程，您可以选择的工作类型。';

  @override
  String get loginWelcomeTitle => '欢迎回来';

  @override
  String get loginWelcomeSubtitle => '登录以继续访问您的工作空间';

  @override
  String get usernameLabel => '用户名';

  @override
  String get passwordLabel => '密码';

  @override
  String get usernameRequired => '请输入用户名';

  @override
  String get passwordRequired => '请输入密码';

  @override
  String get signInButton => '登录';

  @override
  String get loginSuccess => '登录成功';

  @override
  String updateDialogTitle(Object version) {
    return '版本 $version';
  }

  @override
  String get updateDescription => '有新的更新可用！';

  @override
  String get updateNow => '立即更新';

  @override
  String get downloadingTitle => '正在下载...';

  @override
  String get project_search_empty_title => '未找到结果';

  @override
  String get project_search_empty_desc => '请尝试使用其他关键词搜索';

  @override
  String get updateFailed => '更新失败';

  @override
  String get deleteTaskFailed => '删除任务失败';

  @override
  String get storageNotAvailable => '存储不可用';

  @override
  String downloadedFile(Object filename) {
    return '已下载 \$$filename';
  }

  @override
  String get downloadFailed => '下载失败';
}

/// The translations for Chinese, as used in Taiwan (`zh_TW`).
class AppLocalizationsZhTw extends AppLocalizationsZh {
  AppLocalizationsZhTw() : super('zh_TW');

  @override
  String get language => '語言';

  @override
  String get home_retry => '重試';

  @override
  String get home_no_dashboard_data => '無儀表板資料';

  @override
  String get home_kpi_points => 'KPI 分數';

  @override
  String get home_status_done => '已完成';

  @override
  String get home_status_overdue => '已逾期';

  @override
  String get home_status_not_started => '尚未開始';

  @override
  String get home_status_total => '總數';

  @override
  String get home_filters => '篩選';

  @override
  String get home_project => '專案';

  @override
  String get home_month => '月份';

  @override
  String get home_all_projects => '所有專案';

  @override
  String get home_select_project => '選擇專案';

  @override
  String get home_show_all_projects => '顯示所有專案';

  @override
  String get home_select_month => '選擇月份';

  @override
  String get home_show_all_months => '顯示所有月份';

  @override
  String get month_january => '一月';

  @override
  String get month_february => '二月';

  @override
  String get month_march => '三月';

  @override
  String get month_april => '四月';

  @override
  String get month_may => '五月';

  @override
  String get month_june => '六月';

  @override
  String get month_july => '七月';

  @override
  String get month_august => '八月';

  @override
  String get month_september => '九月';

  @override
  String get month_october => '十月';

  @override
  String get month_november => '十一月';

  @override
  String get month_december => '十二月';

  @override
  String get home_project_distribution => '專案分布';

  @override
  String get common_total => '總計';

  @override
  String get home_completion_status => '完成狀態';

  @override
  String get home_done => '已完成';

  @override
  String get home_pending_overdue => '待辦 + 逾期';

  @override
  String get home_points_history => '分數歷史';

  @override
  String get home_no_history => '暫無歷史記錄';

  @override
  String get home_total_points => '總分數';

  @override
  String get common_all => '全部';

  @override
  String get project_title_workspaces => '工作區';

  @override
  String get project_search_hint => '搜尋專案...';

  @override
  String get project_section_starred => '星標';

  @override
  String get project_section_recent => '最近檢視';

  @override
  String get project_section_all => '所有專案';

  @override
  String get project_empty_no_projects => '未找到專案';

  @override
  String get project_empty_no_starred => '無星標專案';

  @override
  String get project_empty_no_recent => '無最近檢視專案';

  @override
  String get project_action_create => '建立專案';

  @override
  String get project_create_title => '建立工作區';

  @override
  String get project_create_success => '工作區建立成功';

  @override
  String get project_field_name => '名稱 *';

  @override
  String get project_field_key => '鍵 *';

  @override
  String get project_field_type => '類型';

  @override
  String get project_field_lead => '負責人';

  @override
  String get project_field_members => '成員';

  @override
  String get project_field_status => '狀態';

  @override
  String get project_hint_name => '例如：Support';

  @override
  String get project_hint_key => '例如：SUP';

  @override
  String get project_select_type => '選擇類型';

  @override
  String get project_select_status => '選擇狀態';

  @override
  String get project_select_department => '部門';

  @override
  String get project_select_lead => '選擇負責人';

  @override
  String get project_select_members => '選擇成員';

  @override
  String get project_add_member => '新增成員';

  @override
  String get common_create => '建立';

  @override
  String get common_done => '完成';

  @override
  String get common_unknown_error => '未知錯誤';

  @override
  String get all_work_title => '所有工作';

  @override
  String get task_filter_status => '狀態';

  @override
  String get task_filter_status_title => '按狀態篩選';

  @override
  String get task_filter_date_title => '按日期篩選';

  @override
  String get task_clear_filters => '清除篩選';

  @override
  String get task_empty_title => '未找到任務';

  @override
  String get task_no_start_date => '無開始日期';

  @override
  String get task_no_due_date => '無截止日期';

  @override
  String get task_unassigned => '未指派';

  @override
  String get task_status_done => '已完成';

  @override
  String get task_status_in_progress => '進行中';

  @override
  String get task_status_in_review => '審核中';

  @override
  String get task_status_todo => '待辦';

  @override
  String get common_clear => '清除';

  @override
  String get notification_title => '通知';

  @override
  String get notification_empty_title => '無通知';

  @override
  String get notification_task_assigned => '任務已指派';

  @override
  String get notification_task_completed => '任務已完成';

  @override
  String get notification_comment_added => '新留言';

  @override
  String get notification_system => '系統';

  @override
  String time_minutes_ago(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 分鐘前',
      one: '$count 分鐘前',
    );
    return '$_temp0';
  }

  @override
  String time_hours_ago(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 小時前',
      one: '$count 小時前',
    );
    return '$_temp0';
  }

  @override
  String time_days_ago(int count) {
    return '$count天前';
  }

  @override
  String get settings_title => '設定';

  @override
  String get settings_section_account => '帳戶';

  @override
  String get settings_section_system => '系統';

  @override
  String get settings_change_password => '更改密碼';

  @override
  String get settings_logout => '登出';

  @override
  String get settings_language => '語言';

  @override
  String get settings_select_language => '選擇語言';

  @override
  String get language_english => 'English';

  @override
  String get language_vietnamese => 'Vietnamese';

  @override
  String get language_chinese_simplified => 'Chinese (Simplified)';

  @override
  String get language_chinese_traditional => 'Chinese (Traditional)';

  @override
  String get change_password_title => '更改密碼';

  @override
  String get change_password_old_label => '舊密碼';

  @override
  String get change_password_new_label => '新密碼';

  @override
  String get change_password_confirm_label => '確認新密碼';

  @override
  String get change_password_submit => '更新密碼';

  @override
  String get change_password_success => '密碼更改成功';

  @override
  String get change_password_error_old_required => '請輸入舊密碼';

  @override
  String get change_password_error_new_required => '請輸入新密碼';

  @override
  String get change_password_error_min_length => '密碼至少6個字元';

  @override
  String get change_password_error_not_match => '密碼不一致';

  @override
  String get nav_home => '首頁';

  @override
  String get nav_workspaces => '工作區';

  @override
  String get nav_all_work => '所有工作';

  @override
  String get nav_notification => '通知';

  @override
  String get completed_tasks => '已完成';

  @override
  String get updated_tasks => '已更新';

  @override
  String get created_tasks => '已建立';

  @override
  String get due_tasks => '即將到期';

  @override
  String get last_7_days => '過去7天';

  @override
  String get next_7_days => '未來7天';

  @override
  String get status_overview => '狀態總覽';

  @override
  String get status_overview_desc => '工作項目快照。';

  @override
  String get total_work_items => '工作項目總數';

  @override
  String get recent_activity => '最近活動';

  @override
  String get recent_activity_desc => '工作區最新更新。';

  @override
  String get time_today => '今天';

  @override
  String get time_yesterday => '昨天';

  @override
  String time_weeks_ago(int count) {
    return '$count週前';
  }

  @override
  String time_months_ago(int count) {
    return '$count個月前';
  }

  @override
  String time_years_ago(int count) {
    return '$count年前';
  }

  @override
  String get tab_summary => '總覽';

  @override
  String get tab_list => '清單';

  @override
  String get tab_board => '看板';

  @override
  String get tab_calendar => '行事曆';

  @override
  String get task_create_failed => '建立任務失敗';

  @override
  String get permission_task_denied => '您無權查看此任務。';

  @override
  String get task_update_status_failed => '更新狀態失敗';

  @override
  String get list_task_title => '任務清單';

  @override
  String list_task_total(Object count) {
    return '總數：$count';
  }

  @override
  String get empty_work_title => '還沒有工作！';

  @override
  String get empty_work_description => '建立一項工作開始吧。';

  @override
  String get today => '今天';

  @override
  String get calendar_empty_title => '尚無任務';

  @override
  String get calendar_empty_description => '此日期沒有到期的工作項目';

  @override
  String get taskNotFound => '任務未找到';

  @override
  String get updateFailureStatus => '更新狀態失敗';

  @override
  String get errorPickingImage => '選取圖片時發生錯誤';

  @override
  String get cannotSelectFile => '無法選取檔案';

  @override
  String get selectAssignees => '選擇執行者';

  @override
  String get selectReporter => '選擇回報者';

  @override
  String get deleteTask => '刪除任務';

  @override
  String confirmDeleteTask(Object taskKey) {
    return '確定要刪除任務 \"$taskKey\" 嗎？此操作無法復原。';
  }

  @override
  String get deleteAttachmentTitle => '刪除附件？';

  @override
  String confirmDeleteAttachment(Object filename) {
    return '確定要刪除 \"$filename\" 嗎？';
  }

  @override
  String get deleteCommentTitle => '刪除評論？';

  @override
  String get confirmDeleteComment => '確定要刪除這則評論嗎？';

  @override
  String get setDate => '設定日期';

  @override
  String get noAttachmentsYet => '尚無附件';

  @override
  String get childWorkItems => '子工作項目';

  @override
  String get noChildTasksYet => '尚無子任務';

  @override
  String get commentsTab => '評論';

  @override
  String get historyTab => '歷史紀錄';

  @override
  String get addCommentHint => '新增評論…';

  @override
  String get commentButton => '評論';

  @override
  String get noCommentsYet => '尚無評論';

  @override
  String get beFirstToComment => '來發表第一則評論吧！';

  @override
  String get noHistory => '尚無歷史紀錄';

  @override
  String get descriptionSection => '描述';

  @override
  String get addDescriptionHint => '新增描述…';

  @override
  String get assigneeSection => '執行者';

  @override
  String get reporterSection => '回報者';

  @override
  String get startDateLabel => '開始日期';

  @override
  String get dueDateLabel => '截止日期';

  @override
  String get attachmentsSection => '附件';

  @override
  String get replyAction => '回覆';

  @override
  String get writeReplyHint => '撰寫回覆…';

  @override
  String get downloadAction => '下載';

  @override
  String get deleteAction => '刪除';

  @override
  String get cancelAction => '取消';

  @override
  String get addAction => '新增';

  @override
  String get noUsers => '尚無使用者';

  @override
  String get addAttachment => '新增附件';

  @override
  String get chooseImage => '選擇圖片';

  @override
  String get selectImageFromGallery => '從相簿選擇圖片';

  @override
  String get chooseFile => '選擇檔案';

  @override
  String get supportedFileTypes => '支援 PDF、DOC、TXT、XLS 檔案';

  @override
  String get priority => '優先級';

  @override
  String get issueType => '議題類型';

  @override
  String get issueTypeDescription => '根據目前工作類型的流程，您可選擇的工作類型。';

  @override
  String get loginWelcomeTitle => '歡迎回來';

  @override
  String get loginWelcomeSubtitle => '登入以繼續進入您的工作空間';

  @override
  String get usernameLabel => '使用者名稱';

  @override
  String get passwordLabel => '密碼';

  @override
  String get usernameRequired => '請輸入使用者名稱';

  @override
  String get passwordRequired => '請輸入密碼';

  @override
  String get signInButton => '登入';

  @override
  String get loginSuccess => '登入成功';

  @override
  String updateDialogTitle(Object version) {
    return '版本 $version';
  }

  @override
  String get updateDescription => '有新的更新可用！';

  @override
  String get updateNow => '立即更新';

  @override
  String get downloadingTitle => '正在下載...';

  @override
  String get project_search_empty_title => '未找到結果';

  @override
  String get project_search_empty_desc => '請試試其他關鍵字';

  @override
  String get updateFailed => '更新失敗';

  @override
  String get deleteTaskFailed => '刪除任務失敗';

  @override
  String get storageNotAvailable => '儲存空間無法使用';

  @override
  String downloadedFile(Object filename) {
    return '已下載 \$$filename';
  }

  @override
  String get downloadFailed => '下載失敗';
}
