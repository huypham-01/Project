// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get language => 'Language';

  @override
  String get home_retry => 'Retry';

  @override
  String get home_no_dashboard_data => 'No dashboard data';

  @override
  String get home_kpi_points => 'KPI POINTS';

  @override
  String get home_status_done => 'DONE';

  @override
  String get home_status_overdue => 'OVERDUE';

  @override
  String get home_status_not_started => 'NOT STARTED';

  @override
  String get home_status_total => 'TOTAL';

  @override
  String get home_filters => 'Filters';

  @override
  String get home_project => 'PROJECT';

  @override
  String get home_month => 'MONTH';

  @override
  String get home_all_projects => 'All Projects';

  @override
  String get home_select_project => 'Select Project';

  @override
  String get home_show_all_projects => 'Show all projects';

  @override
  String get home_select_month => 'Select Month';

  @override
  String get home_show_all_months => 'Show all months';

  @override
  String get month_january => 'January';

  @override
  String get month_february => 'February';

  @override
  String get month_march => 'March';

  @override
  String get month_april => 'April';

  @override
  String get month_may => 'May';

  @override
  String get month_june => 'June';

  @override
  String get month_july => 'July';

  @override
  String get month_august => 'August';

  @override
  String get month_september => 'September';

  @override
  String get month_october => 'October';

  @override
  String get month_november => 'November';

  @override
  String get month_december => 'December';

  @override
  String get home_project_distribution => 'Project Distribution';

  @override
  String get common_total => 'Total';

  @override
  String get home_completion_status => 'Completion Status';

  @override
  String get home_done => 'Done';

  @override
  String get home_pending_overdue => 'Pending + Overdue';

  @override
  String get home_points_history => 'Points History';

  @override
  String get home_no_history => 'No history available';

  @override
  String get home_total_points => 'Total Points';

  @override
  String get common_all => 'All';

  @override
  String get project_title_workspaces => 'Workspaces';

  @override
  String get project_search_hint => 'Search projects...';

  @override
  String get project_section_starred => 'Starred';

  @override
  String get project_section_recent => 'Recently viewed';

  @override
  String get project_section_all => 'All projects';

  @override
  String get project_empty_no_projects => 'No projects found';

  @override
  String get project_empty_no_starred => 'No starred projects';

  @override
  String get project_empty_no_recent => 'No recently viewed projects';

  @override
  String get project_action_create => 'Create project';

  @override
  String get project_create_title => 'Create Space';

  @override
  String get project_create_success => 'Space created successfully';

  @override
  String get project_field_name => 'Name *';

  @override
  String get project_field_key => 'Key *';

  @override
  String get project_field_type => 'Type';

  @override
  String get project_field_lead => 'Lead';

  @override
  String get project_field_members => 'Members';

  @override
  String get project_field_status => 'Status';

  @override
  String get project_hint_name => 'e.g. Support';

  @override
  String get project_hint_key => 'e.g. SUP';

  @override
  String get project_select_type => 'Select type';

  @override
  String get project_select_status => 'Select status';

  @override
  String get project_select_department => 'Department';

  @override
  String get project_select_lead => 'Select lead';

  @override
  String get project_select_members => 'Select members';

  @override
  String get project_add_member => 'Add member';

  @override
  String get common_create => 'Create';

  @override
  String get common_done => 'Done';

  @override
  String get common_unknown_error => 'Unknown error';

  @override
  String get all_work_title => 'All Work';

  @override
  String get task_filter_status => 'Status';

  @override
  String get task_filter_status_title => 'Filter by Status';

  @override
  String get task_filter_date_title => 'Filter by Date';

  @override
  String get task_clear_filters => 'Clear filters';

  @override
  String get task_empty_title => 'No tasks found';

  @override
  String get task_no_start_date => 'No Start Date';

  @override
  String get task_no_due_date => 'No Due Date';

  @override
  String get task_unassigned => 'Unassigned';

  @override
  String get task_status_done => 'Done';

  @override
  String get task_status_in_progress => 'In Progress';

  @override
  String get task_status_in_review => 'In Review';

  @override
  String get task_status_todo => 'To Do';

  @override
  String get common_clear => 'Clear';

  @override
  String get notification_title => 'Notifications';

  @override
  String get notification_empty_title => 'No notifications';

  @override
  String get notification_task_assigned => 'Task assigned';

  @override
  String get notification_task_completed => 'Task completed';

  @override
  String get notification_comment_added => 'New comment';

  @override
  String get notification_system => 'System';

  @override
  String time_minutes_ago(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutes ago',
      one: '$count minute ago',
    );
    return '$_temp0';
  }

  @override
  String time_hours_ago(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hours ago',
      one: '$count hour ago',
    );
    return '$_temp0';
  }

  @override
  String time_days_ago(int count) {
    return '$count days ago';
  }

  @override
  String get settings_title => 'Settings';

  @override
  String get settings_section_account => 'Account';

  @override
  String get settings_section_system => 'System';

  @override
  String get settings_change_password => 'Change password';

  @override
  String get settings_logout => 'Logout';

  @override
  String get settings_language => 'Language';

  @override
  String get settings_select_language => 'Select language';

  @override
  String get language_english => 'English';

  @override
  String get language_vietnamese => 'Vietnamese';

  @override
  String get language_chinese_simplified => 'Chinese (Simplified)';

  @override
  String get language_chinese_traditional => 'Chinese (Traditional)';

  @override
  String get change_password_title => 'Change password';

  @override
  String get change_password_old_label => 'Old password';

  @override
  String get change_password_new_label => 'New password';

  @override
  String get change_password_confirm_label => 'Confirm new password';

  @override
  String get change_password_submit => 'Update password';

  @override
  String get change_password_success => 'Password changed successfully';

  @override
  String get change_password_error_old_required => 'Enter old password';

  @override
  String get change_password_error_new_required => 'Enter new password';

  @override
  String get change_password_error_min_length =>
      'Password must be at least 6 characters';

  @override
  String get change_password_error_not_match => 'Password does not match';

  @override
  String get nav_home => 'Home';

  @override
  String get nav_workspaces => 'Workspaces';

  @override
  String get nav_all_work => 'All Work';

  @override
  String get nav_notification => 'Notification';

  @override
  String get completed_tasks => 'Done';

  @override
  String get updated_tasks => 'Updated';

  @override
  String get created_tasks => 'Created';

  @override
  String get due_tasks => 'Due soon';

  @override
  String get last_7_days => 'in the last 7 days';

  @override
  String get next_7_days => 'in the next 7 days';

  @override
  String get status_overview => 'Status overview';

  @override
  String get status_overview_desc => 'Snapshot of work items.';

  @override
  String get total_work_items => 'Total work items';

  @override
  String get recent_activity => 'Recent activity';

  @override
  String get recent_activity_desc => 'Latest updates across the space.';

  @override
  String get time_today => 'Today';

  @override
  String get time_yesterday => 'Yesterday';

  @override
  String time_weeks_ago(int count) {
    return '$count weeks ago';
  }

  @override
  String time_months_ago(int count) {
    return '$count months ago';
  }

  @override
  String time_years_ago(int count) {
    return '$count years ago';
  }

  @override
  String get tab_summary => 'Summary';

  @override
  String get tab_list => 'List';

  @override
  String get tab_board => 'Board';

  @override
  String get tab_calendar => 'Calendar';

  @override
  String get task_create_failed => 'Create task failed';

  @override
  String get permission_task_denied =>
      'You don’t have permission to view this task.';

  @override
  String get task_update_status_failed => 'Update failure status';

  @override
  String get list_task_title => 'List Task';

  @override
  String list_task_total(Object count) {
    return 'Total: $count';
  }

  @override
  String get empty_work_title => 'No work yet!';

  @override
  String get empty_work_description => 'Create a work item to get started.';

  @override
  String get today => 'Today';

  @override
  String get calendar_empty_title => 'Nothing scheduled yet';

  @override
  String get calendar_empty_description =>
      'There aren\'t any work items due on this date';

  @override
  String get taskNotFound => 'Task not found';

  @override
  String get updateFailureStatus => 'Update failure status';

  @override
  String get errorPickingImage => 'Error picking image';

  @override
  String get cannotSelectFile => 'Cannot select file';

  @override
  String get selectAssignees => 'Select assignees';

  @override
  String get selectReporter => 'Select reporter';

  @override
  String get deleteTask => 'Delete task';

  @override
  String confirmDeleteTask(Object taskKey) {
    return 'Are you sure you want to delete this task \"$taskKey\"? This action cannot be undone.';
  }

  @override
  String get deleteAttachmentTitle => 'Delete attachment?';

  @override
  String confirmDeleteAttachment(Object filename) {
    return 'Are you sure you want to delete \"$filename\"?';
  }

  @override
  String get deleteCommentTitle => 'Delete Comment?';

  @override
  String get confirmDeleteComment =>
      'Are you sure you want to delete this comment?';

  @override
  String get setDate => 'Set date';

  @override
  String get noAttachmentsYet => 'No attachments yet';

  @override
  String get childWorkItems => 'Child Work Items';

  @override
  String get noChildTasksYet => 'No child tasks yet';

  @override
  String get commentsTab => 'Comments';

  @override
  String get historyTab => 'History';

  @override
  String get addCommentHint => 'Add a comment...';

  @override
  String get commentButton => 'Comment';

  @override
  String get noCommentsYet => 'No comments yet';

  @override
  String get beFirstToComment => 'Be the first to comment!';

  @override
  String get noHistory => 'No history';

  @override
  String get descriptionSection => 'Description';

  @override
  String get addDescriptionHint => 'Add a description...';

  @override
  String get assigneeSection => 'Assignee';

  @override
  String get reporterSection => 'Reporter';

  @override
  String get startDateLabel => 'Start Date';

  @override
  String get dueDateLabel => 'Due Date';

  @override
  String get attachmentsSection => 'Attachments';

  @override
  String get replyAction => 'Reply';

  @override
  String get writeReplyHint => 'Write a reply...';

  @override
  String get downloadAction => 'Download';

  @override
  String get deleteAction => 'Delete';

  @override
  String get cancelAction => 'Cancel';

  @override
  String get addAction => 'Add';

  @override
  String get noUsers => 'No users';

  @override
  String get addAttachment => 'Add Attachment';

  @override
  String get chooseImage => 'Choose Image';

  @override
  String get selectImageFromGallery => 'Select image from gallery';

  @override
  String get chooseFile => 'Choose File';

  @override
  String get supportedFileTypes => 'PDF, DOC, TXT, XLS files';

  @override
  String get priority => 'Priority';

  @override
  String get issueType => 'Issue Type';

  @override
  String get issueTypeDescription =>
      'These are the work types you can choose, based on the workflow of the current work type.';

  @override
  String get loginWelcomeTitle => 'Welcome back';

  @override
  String get loginWelcomeSubtitle => 'Sign in to continue to your workspace';

  @override
  String get usernameLabel => 'Username';

  @override
  String get passwordLabel => 'Password';

  @override
  String get usernameRequired => 'Please enter your username';

  @override
  String get passwordRequired => 'Please enter your password';

  @override
  String get signInButton => 'Sign in';

  @override
  String get loginSuccess => 'Login successfully';

  @override
  String updateDialogTitle(Object version) {
    return 'Version: $version';
  }

  @override
  String get updateDescription => 'A new update is available!';

  @override
  String get updateNow => 'Update now';

  @override
  String get downloadingTitle => 'Downloading...';

  @override
  String get project_search_empty_title => 'No results found';

  @override
  String get project_search_empty_desc =>
      'Try searching with different keywords';

  @override
  String get updateFailed => 'Update failed';

  @override
  String get deleteTaskFailed => 'Delete task failed';

  @override
  String get storageNotAvailable => 'Storage not available';

  @override
  String downloadedFile(Object filename) {
    return 'Downloaded \$$filename';
  }

  @override
  String get downloadFailed => 'Download failed';
}
