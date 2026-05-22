import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_vi.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('vi'),
    Locale('zh'),
    Locale('zh', 'TW'),
  ];

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @home_retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get home_retry;

  /// No description provided for @home_no_dashboard_data.
  ///
  /// In en, this message translates to:
  /// **'No dashboard data'**
  String get home_no_dashboard_data;

  /// No description provided for @home_kpi_points.
  ///
  /// In en, this message translates to:
  /// **'KPI POINTS'**
  String get home_kpi_points;

  /// No description provided for @home_status_done.
  ///
  /// In en, this message translates to:
  /// **'DONE'**
  String get home_status_done;

  /// No description provided for @home_status_overdue.
  ///
  /// In en, this message translates to:
  /// **'OVERDUE'**
  String get home_status_overdue;

  /// No description provided for @home_status_not_started.
  ///
  /// In en, this message translates to:
  /// **'NOT STARTED'**
  String get home_status_not_started;

  /// No description provided for @home_status_total.
  ///
  /// In en, this message translates to:
  /// **'TOTAL'**
  String get home_status_total;

  /// No description provided for @home_filters.
  ///
  /// In en, this message translates to:
  /// **'Filters'**
  String get home_filters;

  /// No description provided for @home_project.
  ///
  /// In en, this message translates to:
  /// **'PROJECT'**
  String get home_project;

  /// No description provided for @home_month.
  ///
  /// In en, this message translates to:
  /// **'MONTH'**
  String get home_month;

  /// No description provided for @home_all_projects.
  ///
  /// In en, this message translates to:
  /// **'All Projects'**
  String get home_all_projects;

  /// No description provided for @home_select_project.
  ///
  /// In en, this message translates to:
  /// **'Select Project'**
  String get home_select_project;

  /// No description provided for @home_show_all_projects.
  ///
  /// In en, this message translates to:
  /// **'Show all projects'**
  String get home_show_all_projects;

  /// No description provided for @home_select_month.
  ///
  /// In en, this message translates to:
  /// **'Select Month'**
  String get home_select_month;

  /// No description provided for @home_show_all_months.
  ///
  /// In en, this message translates to:
  /// **'Show all months'**
  String get home_show_all_months;

  /// No description provided for @month_january.
  ///
  /// In en, this message translates to:
  /// **'January'**
  String get month_january;

  /// No description provided for @month_february.
  ///
  /// In en, this message translates to:
  /// **'February'**
  String get month_february;

  /// No description provided for @month_march.
  ///
  /// In en, this message translates to:
  /// **'March'**
  String get month_march;

  /// No description provided for @month_april.
  ///
  /// In en, this message translates to:
  /// **'April'**
  String get month_april;

  /// No description provided for @month_may.
  ///
  /// In en, this message translates to:
  /// **'May'**
  String get month_may;

  /// No description provided for @month_june.
  ///
  /// In en, this message translates to:
  /// **'June'**
  String get month_june;

  /// No description provided for @month_july.
  ///
  /// In en, this message translates to:
  /// **'July'**
  String get month_july;

  /// No description provided for @month_august.
  ///
  /// In en, this message translates to:
  /// **'August'**
  String get month_august;

  /// No description provided for @month_september.
  ///
  /// In en, this message translates to:
  /// **'September'**
  String get month_september;

  /// No description provided for @month_october.
  ///
  /// In en, this message translates to:
  /// **'October'**
  String get month_october;

  /// No description provided for @month_november.
  ///
  /// In en, this message translates to:
  /// **'November'**
  String get month_november;

  /// No description provided for @month_december.
  ///
  /// In en, this message translates to:
  /// **'December'**
  String get month_december;

  /// No description provided for @home_project_distribution.
  ///
  /// In en, this message translates to:
  /// **'Project Distribution'**
  String get home_project_distribution;

  /// No description provided for @common_total.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get common_total;

  /// No description provided for @home_completion_status.
  ///
  /// In en, this message translates to:
  /// **'Completion Status'**
  String get home_completion_status;

  /// No description provided for @home_done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get home_done;

  /// No description provided for @home_pending_overdue.
  ///
  /// In en, this message translates to:
  /// **'Pending + Overdue'**
  String get home_pending_overdue;

  /// No description provided for @home_points_history.
  ///
  /// In en, this message translates to:
  /// **'Points History'**
  String get home_points_history;

  /// No description provided for @home_no_history.
  ///
  /// In en, this message translates to:
  /// **'No history available'**
  String get home_no_history;

  /// No description provided for @home_total_points.
  ///
  /// In en, this message translates to:
  /// **'Total Points'**
  String get home_total_points;

  /// No description provided for @common_all.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get common_all;

  /// No description provided for @project_title_workspaces.
  ///
  /// In en, this message translates to:
  /// **'Workspaces'**
  String get project_title_workspaces;

  /// No description provided for @project_search_hint.
  ///
  /// In en, this message translates to:
  /// **'Search projects...'**
  String get project_search_hint;

  /// No description provided for @project_section_starred.
  ///
  /// In en, this message translates to:
  /// **'Starred'**
  String get project_section_starred;

  /// No description provided for @project_section_recent.
  ///
  /// In en, this message translates to:
  /// **'Recently viewed'**
  String get project_section_recent;

  /// No description provided for @project_section_all.
  ///
  /// In en, this message translates to:
  /// **'All projects'**
  String get project_section_all;

  /// No description provided for @project_empty_no_projects.
  ///
  /// In en, this message translates to:
  /// **'No projects found'**
  String get project_empty_no_projects;

  /// No description provided for @project_empty_no_starred.
  ///
  /// In en, this message translates to:
  /// **'No starred projects'**
  String get project_empty_no_starred;

  /// No description provided for @project_empty_no_recent.
  ///
  /// In en, this message translates to:
  /// **'No recently viewed projects'**
  String get project_empty_no_recent;

  /// No description provided for @project_action_create.
  ///
  /// In en, this message translates to:
  /// **'Create project'**
  String get project_action_create;

  /// No description provided for @project_create_title.
  ///
  /// In en, this message translates to:
  /// **'Create Space'**
  String get project_create_title;

  /// No description provided for @project_create_success.
  ///
  /// In en, this message translates to:
  /// **'Space created successfully'**
  String get project_create_success;

  /// No description provided for @project_field_name.
  ///
  /// In en, this message translates to:
  /// **'Name *'**
  String get project_field_name;

  /// No description provided for @project_field_key.
  ///
  /// In en, this message translates to:
  /// **'Key *'**
  String get project_field_key;

  /// No description provided for @project_field_type.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get project_field_type;

  /// No description provided for @project_field_lead.
  ///
  /// In en, this message translates to:
  /// **'Lead'**
  String get project_field_lead;

  /// No description provided for @project_field_members.
  ///
  /// In en, this message translates to:
  /// **'Members'**
  String get project_field_members;

  /// No description provided for @project_field_status.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get project_field_status;

  /// No description provided for @project_hint_name.
  ///
  /// In en, this message translates to:
  /// **'e.g. Support'**
  String get project_hint_name;

  /// No description provided for @project_hint_key.
  ///
  /// In en, this message translates to:
  /// **'e.g. SUP'**
  String get project_hint_key;

  /// No description provided for @project_select_type.
  ///
  /// In en, this message translates to:
  /// **'Select type'**
  String get project_select_type;

  /// No description provided for @project_select_status.
  ///
  /// In en, this message translates to:
  /// **'Select status'**
  String get project_select_status;

  /// No description provided for @project_select_department.
  ///
  /// In en, this message translates to:
  /// **'Department'**
  String get project_select_department;

  /// No description provided for @project_select_lead.
  ///
  /// In en, this message translates to:
  /// **'Select lead'**
  String get project_select_lead;

  /// No description provided for @project_select_members.
  ///
  /// In en, this message translates to:
  /// **'Select members'**
  String get project_select_members;

  /// No description provided for @project_add_member.
  ///
  /// In en, this message translates to:
  /// **'Add member'**
  String get project_add_member;

  /// No description provided for @common_create.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get common_create;

  /// No description provided for @common_done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get common_done;

  /// No description provided for @common_unknown_error.
  ///
  /// In en, this message translates to:
  /// **'Unknown error'**
  String get common_unknown_error;

  /// No description provided for @all_work_title.
  ///
  /// In en, this message translates to:
  /// **'All Work'**
  String get all_work_title;

  /// No description provided for @task_filter_status.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get task_filter_status;

  /// No description provided for @task_filter_status_title.
  ///
  /// In en, this message translates to:
  /// **'Filter by Status'**
  String get task_filter_status_title;

  /// No description provided for @task_filter_date_title.
  ///
  /// In en, this message translates to:
  /// **'Filter by Date'**
  String get task_filter_date_title;

  /// No description provided for @task_clear_filters.
  ///
  /// In en, this message translates to:
  /// **'Clear filters'**
  String get task_clear_filters;

  /// No description provided for @task_empty_title.
  ///
  /// In en, this message translates to:
  /// **'No tasks found'**
  String get task_empty_title;

  /// No description provided for @task_no_start_date.
  ///
  /// In en, this message translates to:
  /// **'No Start Date'**
  String get task_no_start_date;

  /// No description provided for @task_no_due_date.
  ///
  /// In en, this message translates to:
  /// **'No Due Date'**
  String get task_no_due_date;

  /// No description provided for @task_unassigned.
  ///
  /// In en, this message translates to:
  /// **'Unassigned'**
  String get task_unassigned;

  /// No description provided for @task_status_done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get task_status_done;

  /// No description provided for @task_status_in_progress.
  ///
  /// In en, this message translates to:
  /// **'In Progress'**
  String get task_status_in_progress;

  /// No description provided for @task_status_in_review.
  ///
  /// In en, this message translates to:
  /// **'In Review'**
  String get task_status_in_review;

  /// No description provided for @task_status_todo.
  ///
  /// In en, this message translates to:
  /// **'To Do'**
  String get task_status_todo;

  /// No description provided for @common_clear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get common_clear;

  /// No description provided for @notification_title.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notification_title;

  /// No description provided for @notification_empty_title.
  ///
  /// In en, this message translates to:
  /// **'No notifications'**
  String get notification_empty_title;

  /// No description provided for @notification_task_assigned.
  ///
  /// In en, this message translates to:
  /// **'Task assigned'**
  String get notification_task_assigned;

  /// No description provided for @notification_task_completed.
  ///
  /// In en, this message translates to:
  /// **'Task completed'**
  String get notification_task_completed;

  /// No description provided for @notification_comment_added.
  ///
  /// In en, this message translates to:
  /// **'New comment'**
  String get notification_comment_added;

  /// No description provided for @notification_system.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get notification_system;

  /// No description provided for @time_minutes_ago.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one {{count} minute ago} other {{count} minutes ago}}'**
  String time_minutes_ago(num count);

  /// No description provided for @time_hours_ago.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one {{count} hour ago} other {{count} hours ago}}'**
  String time_hours_ago(num count);

  /// No description provided for @time_days_ago.
  ///
  /// In en, this message translates to:
  /// **'{count} days ago'**
  String time_days_ago(int count);

  /// No description provided for @settings_title.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings_title;

  /// No description provided for @settings_section_account.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get settings_section_account;

  /// No description provided for @settings_section_system.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get settings_section_system;

  /// No description provided for @settings_change_password.
  ///
  /// In en, this message translates to:
  /// **'Change password'**
  String get settings_change_password;

  /// No description provided for @settings_logout.
  ///
  /// In en, this message translates to:
  /// **'Logout'**
  String get settings_logout;

  /// No description provided for @settings_language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settings_language;

  /// No description provided for @settings_select_language.
  ///
  /// In en, this message translates to:
  /// **'Select language'**
  String get settings_select_language;

  /// No description provided for @language_english.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get language_english;

  /// No description provided for @language_vietnamese.
  ///
  /// In en, this message translates to:
  /// **'Vietnamese'**
  String get language_vietnamese;

  /// No description provided for @language_chinese_simplified.
  ///
  /// In en, this message translates to:
  /// **'Chinese (Simplified)'**
  String get language_chinese_simplified;

  /// No description provided for @language_chinese_traditional.
  ///
  /// In en, this message translates to:
  /// **'Chinese (Traditional)'**
  String get language_chinese_traditional;

  /// No description provided for @change_password_title.
  ///
  /// In en, this message translates to:
  /// **'Change password'**
  String get change_password_title;

  /// No description provided for @change_password_old_label.
  ///
  /// In en, this message translates to:
  /// **'Old password'**
  String get change_password_old_label;

  /// No description provided for @change_password_new_label.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get change_password_new_label;

  /// No description provided for @change_password_confirm_label.
  ///
  /// In en, this message translates to:
  /// **'Confirm new password'**
  String get change_password_confirm_label;

  /// No description provided for @change_password_submit.
  ///
  /// In en, this message translates to:
  /// **'Update password'**
  String get change_password_submit;

  /// No description provided for @change_password_success.
  ///
  /// In en, this message translates to:
  /// **'Password changed successfully'**
  String get change_password_success;

  /// No description provided for @change_password_error_old_required.
  ///
  /// In en, this message translates to:
  /// **'Enter old password'**
  String get change_password_error_old_required;

  /// No description provided for @change_password_error_new_required.
  ///
  /// In en, this message translates to:
  /// **'Enter new password'**
  String get change_password_error_new_required;

  /// No description provided for @change_password_error_min_length.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 6 characters'**
  String get change_password_error_min_length;

  /// No description provided for @change_password_error_not_match.
  ///
  /// In en, this message translates to:
  /// **'Password does not match'**
  String get change_password_error_not_match;

  /// No description provided for @nav_home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get nav_home;

  /// No description provided for @nav_workspaces.
  ///
  /// In en, this message translates to:
  /// **'Workspaces'**
  String get nav_workspaces;

  /// No description provided for @nav_all_work.
  ///
  /// In en, this message translates to:
  /// **'All Work'**
  String get nav_all_work;

  /// No description provided for @nav_notification.
  ///
  /// In en, this message translates to:
  /// **'Notification'**
  String get nav_notification;

  /// No description provided for @completed_tasks.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get completed_tasks;

  /// No description provided for @updated_tasks.
  ///
  /// In en, this message translates to:
  /// **'Updated'**
  String get updated_tasks;

  /// No description provided for @created_tasks.
  ///
  /// In en, this message translates to:
  /// **'Created'**
  String get created_tasks;

  /// No description provided for @due_tasks.
  ///
  /// In en, this message translates to:
  /// **'Due soon'**
  String get due_tasks;

  /// No description provided for @last_7_days.
  ///
  /// In en, this message translates to:
  /// **'in the last 7 days'**
  String get last_7_days;

  /// No description provided for @next_7_days.
  ///
  /// In en, this message translates to:
  /// **'in the next 7 days'**
  String get next_7_days;

  /// No description provided for @status_overview.
  ///
  /// In en, this message translates to:
  /// **'Status overview'**
  String get status_overview;

  /// No description provided for @status_overview_desc.
  ///
  /// In en, this message translates to:
  /// **'Snapshot of work items.'**
  String get status_overview_desc;

  /// No description provided for @total_work_items.
  ///
  /// In en, this message translates to:
  /// **'Total work items'**
  String get total_work_items;

  /// No description provided for @recent_activity.
  ///
  /// In en, this message translates to:
  /// **'Recent activity'**
  String get recent_activity;

  /// No description provided for @recent_activity_desc.
  ///
  /// In en, this message translates to:
  /// **'Latest updates across the space.'**
  String get recent_activity_desc;

  /// No description provided for @time_today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get time_today;

  /// No description provided for @time_yesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get time_yesterday;

  /// No description provided for @time_weeks_ago.
  ///
  /// In en, this message translates to:
  /// **'{count} weeks ago'**
  String time_weeks_ago(int count);

  /// No description provided for @time_months_ago.
  ///
  /// In en, this message translates to:
  /// **'{count} months ago'**
  String time_months_ago(int count);

  /// No description provided for @time_years_ago.
  ///
  /// In en, this message translates to:
  /// **'{count} years ago'**
  String time_years_ago(int count);

  /// No description provided for @tab_summary.
  ///
  /// In en, this message translates to:
  /// **'Summary'**
  String get tab_summary;

  /// No description provided for @tab_list.
  ///
  /// In en, this message translates to:
  /// **'List'**
  String get tab_list;

  /// No description provided for @tab_board.
  ///
  /// In en, this message translates to:
  /// **'Board'**
  String get tab_board;

  /// No description provided for @tab_calendar.
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get tab_calendar;

  /// No description provided for @task_create_failed.
  ///
  /// In en, this message translates to:
  /// **'Create task failed'**
  String get task_create_failed;

  /// No description provided for @permission_task_denied.
  ///
  /// In en, this message translates to:
  /// **'You don’t have permission to view this task.'**
  String get permission_task_denied;

  /// No description provided for @task_update_status_failed.
  ///
  /// In en, this message translates to:
  /// **'Update failure status'**
  String get task_update_status_failed;

  /// No description provided for @list_task_title.
  ///
  /// In en, this message translates to:
  /// **'List Task'**
  String get list_task_title;

  /// No description provided for @list_task_total.
  ///
  /// In en, this message translates to:
  /// **'Total: {count}'**
  String list_task_total(Object count);

  /// No description provided for @empty_work_title.
  ///
  /// In en, this message translates to:
  /// **'No work yet!'**
  String get empty_work_title;

  /// No description provided for @empty_work_description.
  ///
  /// In en, this message translates to:
  /// **'Create a work item to get started.'**
  String get empty_work_description;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @calendar_empty_title.
  ///
  /// In en, this message translates to:
  /// **'Nothing scheduled yet'**
  String get calendar_empty_title;

  /// No description provided for @calendar_empty_description.
  ///
  /// In en, this message translates to:
  /// **'There aren\'t any work items due on this date'**
  String get calendar_empty_description;

  /// No description provided for @taskNotFound.
  ///
  /// In en, this message translates to:
  /// **'Task not found'**
  String get taskNotFound;

  /// No description provided for @updateFailureStatus.
  ///
  /// In en, this message translates to:
  /// **'Update failure status'**
  String get updateFailureStatus;

  /// No description provided for @errorPickingImage.
  ///
  /// In en, this message translates to:
  /// **'Error picking image'**
  String get errorPickingImage;

  /// No description provided for @cannotSelectFile.
  ///
  /// In en, this message translates to:
  /// **'Cannot select file'**
  String get cannotSelectFile;

  /// No description provided for @selectAssignees.
  ///
  /// In en, this message translates to:
  /// **'Select assignees'**
  String get selectAssignees;

  /// No description provided for @selectReporter.
  ///
  /// In en, this message translates to:
  /// **'Select reporter'**
  String get selectReporter;

  /// No description provided for @deleteTask.
  ///
  /// In en, this message translates to:
  /// **'Delete task'**
  String get deleteTask;

  /// No description provided for @confirmDeleteTask.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete this task \"{taskKey}\"? This action cannot be undone.'**
  String confirmDeleteTask(Object taskKey);

  /// No description provided for @deleteAttachmentTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete attachment?'**
  String get deleteAttachmentTitle;

  /// No description provided for @confirmDeleteAttachment.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete \"{filename}\"?'**
  String confirmDeleteAttachment(Object filename);

  /// No description provided for @deleteCommentTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete Comment?'**
  String get deleteCommentTitle;

  /// No description provided for @confirmDeleteComment.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete this comment?'**
  String get confirmDeleteComment;

  /// No description provided for @setDate.
  ///
  /// In en, this message translates to:
  /// **'Set date'**
  String get setDate;

  /// No description provided for @noAttachmentsYet.
  ///
  /// In en, this message translates to:
  /// **'No attachments yet'**
  String get noAttachmentsYet;

  /// No description provided for @childWorkItems.
  ///
  /// In en, this message translates to:
  /// **'Child Work Items'**
  String get childWorkItems;

  /// No description provided for @noChildTasksYet.
  ///
  /// In en, this message translates to:
  /// **'No child tasks yet'**
  String get noChildTasksYet;

  /// No description provided for @commentsTab.
  ///
  /// In en, this message translates to:
  /// **'Comments'**
  String get commentsTab;

  /// No description provided for @historyTab.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get historyTab;

  /// No description provided for @addCommentHint.
  ///
  /// In en, this message translates to:
  /// **'Add a comment...'**
  String get addCommentHint;

  /// No description provided for @commentButton.
  ///
  /// In en, this message translates to:
  /// **'Comment'**
  String get commentButton;

  /// No description provided for @noCommentsYet.
  ///
  /// In en, this message translates to:
  /// **'No comments yet'**
  String get noCommentsYet;

  /// No description provided for @beFirstToComment.
  ///
  /// In en, this message translates to:
  /// **'Be the first to comment!'**
  String get beFirstToComment;

  /// No description provided for @noHistory.
  ///
  /// In en, this message translates to:
  /// **'No history'**
  String get noHistory;

  /// No description provided for @descriptionSection.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get descriptionSection;

  /// No description provided for @addDescriptionHint.
  ///
  /// In en, this message translates to:
  /// **'Add a description...'**
  String get addDescriptionHint;

  /// No description provided for @assigneeSection.
  ///
  /// In en, this message translates to:
  /// **'Assignee'**
  String get assigneeSection;

  /// No description provided for @reporterSection.
  ///
  /// In en, this message translates to:
  /// **'Reporter'**
  String get reporterSection;

  /// No description provided for @startDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Start Date'**
  String get startDateLabel;

  /// No description provided for @dueDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Due Date'**
  String get dueDateLabel;

  /// No description provided for @attachmentsSection.
  ///
  /// In en, this message translates to:
  /// **'Attachments'**
  String get attachmentsSection;

  /// No description provided for @replyAction.
  ///
  /// In en, this message translates to:
  /// **'Reply'**
  String get replyAction;

  /// No description provided for @writeReplyHint.
  ///
  /// In en, this message translates to:
  /// **'Write a reply...'**
  String get writeReplyHint;

  /// No description provided for @downloadAction.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get downloadAction;

  /// No description provided for @deleteAction.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get deleteAction;

  /// No description provided for @cancelAction.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancelAction;

  /// No description provided for @addAction.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get addAction;

  /// No description provided for @noUsers.
  ///
  /// In en, this message translates to:
  /// **'No users'**
  String get noUsers;

  /// No description provided for @addAttachment.
  ///
  /// In en, this message translates to:
  /// **'Add Attachment'**
  String get addAttachment;

  /// No description provided for @chooseImage.
  ///
  /// In en, this message translates to:
  /// **'Choose Image'**
  String get chooseImage;

  /// No description provided for @selectImageFromGallery.
  ///
  /// In en, this message translates to:
  /// **'Select image from gallery'**
  String get selectImageFromGallery;

  /// No description provided for @chooseFile.
  ///
  /// In en, this message translates to:
  /// **'Choose File'**
  String get chooseFile;

  /// No description provided for @supportedFileTypes.
  ///
  /// In en, this message translates to:
  /// **'PDF, DOC, TXT, XLS files'**
  String get supportedFileTypes;

  /// No description provided for @priority.
  ///
  /// In en, this message translates to:
  /// **'Priority'**
  String get priority;

  /// No description provided for @issueType.
  ///
  /// In en, this message translates to:
  /// **'Issue Type'**
  String get issueType;

  /// No description provided for @issueTypeDescription.
  ///
  /// In en, this message translates to:
  /// **'These are the work types you can choose, based on the workflow of the current work type.'**
  String get issueTypeDescription;

  /// No description provided for @loginWelcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome back'**
  String get loginWelcomeTitle;

  /// No description provided for @loginWelcomeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to continue to your workspace'**
  String get loginWelcomeSubtitle;

  /// No description provided for @usernameLabel.
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get usernameLabel;

  /// No description provided for @passwordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get passwordLabel;

  /// No description provided for @usernameRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter your username'**
  String get usernameRequired;

  /// No description provided for @passwordRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter your password'**
  String get passwordRequired;

  /// No description provided for @signInButton.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signInButton;

  /// No description provided for @loginSuccess.
  ///
  /// In en, this message translates to:
  /// **'Login successfully'**
  String get loginSuccess;

  /// No description provided for @updateDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Version: {version}'**
  String updateDialogTitle(Object version);

  /// No description provided for @updateDescription.
  ///
  /// In en, this message translates to:
  /// **'A new update is available!'**
  String get updateDescription;

  /// No description provided for @updateNow.
  ///
  /// In en, this message translates to:
  /// **'Update now'**
  String get updateNow;

  /// No description provided for @downloadingTitle.
  ///
  /// In en, this message translates to:
  /// **'Downloading...'**
  String get downloadingTitle;

  /// No description provided for @project_search_empty_title.
  ///
  /// In en, this message translates to:
  /// **'No results found'**
  String get project_search_empty_title;

  /// No description provided for @project_search_empty_desc.
  ///
  /// In en, this message translates to:
  /// **'Try searching with different keywords'**
  String get project_search_empty_desc;

  /// No description provided for @updateFailed.
  ///
  /// In en, this message translates to:
  /// **'Update failed'**
  String get updateFailed;

  /// No description provided for @deleteTaskFailed.
  ///
  /// In en, this message translates to:
  /// **'Delete task failed'**
  String get deleteTaskFailed;

  /// No description provided for @storageNotAvailable.
  ///
  /// In en, this message translates to:
  /// **'Storage not available'**
  String get storageNotAvailable;

  /// No description provided for @downloadedFile.
  ///
  /// In en, this message translates to:
  /// **'Downloaded \${filename}'**
  String downloadedFile(Object filename);

  /// No description provided for @downloadFailed.
  ///
  /// In en, this message translates to:
  /// **'Download failed'**
  String get downloadFailed;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'vi', 'zh'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when language+country codes are specified.
  switch (locale.languageCode) {
    case 'zh':
      {
        switch (locale.countryCode) {
          case 'TW':
            return AppLocalizationsZhTw();
        }
        break;
      }
  }

  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'vi':
      return AppLocalizationsVi();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
