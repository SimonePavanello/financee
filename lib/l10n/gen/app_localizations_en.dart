// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Financee';

  @override
  String get today => 'Today';

  @override
  String get yesterday => 'Yesterday';

  @override
  String fileSizeBytes(Object count) {
    return '$count bytes';
  }

  @override
  String get previous => 'Previous';

  @override
  String get next => 'Next';

  @override
  String get somethingWentWrong => 'Something went wrong';

  @override
  String get showBalances => 'Show balances';

  @override
  String get hideBalances => 'Hide balances';

  @override
  String inVouchers(Object amount) {
    return '$amount in vouchers';
  }

  @override
  String inVouchersOf(Object amount) {
    return 'in vouchers, of $amount';
  }

  @override
  String plusInVouchers(Object amount) {
    return '+ $amount in vouchers';
  }

  @override
  String get income => 'Income';

  @override
  String get expense => 'Expense';

  @override
  String debtLabel(Object name) {
    return 'Debt: $name';
  }

  @override
  String get paidPartlyWithVouchers => 'Paid partly with meal vouchers';

  @override
  String get debtPayment => 'Debt payment';

  @override
  String get oneAttachment => 'One attachment';

  @override
  String attachmentsCount(Object count) {
    return '$count attachments';
  }

  @override
  String get tabHome => 'Home';

  @override
  String get tabMovements => 'Activity';

  @override
  String get tabAccounts => 'Accounts';

  @override
  String get tabReports => 'Reports';

  @override
  String get tabRecurring => 'Recurring';

  @override
  String get addFabSemantics =>
      'New transaction. Hold and swipe up for the assistant.';

  @override
  String get openAssistant => 'Open the assistant';

  @override
  String get releaseToTalk => 'Release to talk';

  @override
  String get swipeUpForAssistant => 'Swipe up for the assistant';

  @override
  String get review => 'Review';

  @override
  String get transactionSaved => 'Transaction saved';

  @override
  String budgetsReachedThreshold(Object count, Object names) {
    return '$count budgets have reached the threshold: $names.';
  }

  @override
  String get close => 'Close';

  @override
  String get viewBudgets => 'View budgets';

  @override
  String get newTransaction => 'New transaction';

  @override
  String get goodNight => 'Good night';

  @override
  String get goodMorning => 'Good morning';

  @override
  String get goodAfternoon => 'Good afternoon';

  @override
  String get goodEvening => 'Good evening';

  @override
  String get yourOverview => 'Your overview';

  @override
  String get settings => 'Settings';

  @override
  String get assistant => 'Assistant';

  @override
  String sampleTransactionsAdded(Object count) {
    return 'Added $count sample transactions';
  }

  @override
  String get welcome => 'Welcome!';

  @override
  String get welcomeMessage =>
      'Record your first transaction or explore the app with six months of sample data.';

  @override
  String get addTransaction => 'Add transaction';

  @override
  String get sampleData => 'Sample data';

  @override
  String balanceOfMonth(Object month) {
    return '$month balance';
  }

  @override
  String savingsRate(Object percent) {
    return 'Savings $percent';
  }

  @override
  String expensesSameAs(Object month) {
    return 'Expenses same as $month';
  }

  @override
  String expensesChangeVs(Object change, Object month) {
    return 'Expenses $change vs $month';
  }

  @override
  String get incomePlural => 'Income';

  @override
  String get expensesPlural => 'Expenses';

  @override
  String get dailyAverage => 'Daily average';

  @override
  String overDays(Object days) {
    return 'over $days';
  }

  @override
  String get dayOne => 'day';

  @override
  String get dayMany => 'days';

  @override
  String get incomeOne => 'income';

  @override
  String get incomeMany => 'incomes';

  @override
  String get expenseOne => 'expense';

  @override
  String get expenseMany => 'expenses';

  @override
  String get biggestExpense => 'Biggest expense';

  @override
  String get noExpenses => 'No expenses';

  @override
  String get topCategory => 'Top category';

  @override
  String shareOfExpenses(Object percent) {
    return '$percent of expenses';
  }

  @override
  String get noExpensesThisMonth => 'No expenses recorded this month.';

  @override
  String get noIncomeThisMonth => 'No income recorded this month.';

  @override
  String get whereYourMoneyGoes => 'Where your money goes';

  @override
  String get byCategory => 'Breakdown by category';

  @override
  String get trend => 'Trend';

  @override
  String get last6Months => 'Last 6 months';

  @override
  String get avgIncomePerMonth => 'Avg income / month';

  @override
  String get avgExpensesPerMonth => 'Avg expenses / month';

  @override
  String get chartWillFill =>
      'The chart will fill up as you record transactions.';

  @override
  String get latestTransactions => 'Latest transactions';

  @override
  String get viewAll => 'View all';

  @override
  String get noTransactionsThisMonth => 'No transactions this month.';

  @override
  String get yourAccounts => 'Your accounts';

  @override
  String netWorth(Object amount) {
    return 'Net worth $amount';
  }

  @override
  String get manage => 'Manage';

  @override
  String andMoreAccounts(Object accounts) {
    return 'and $accounts';
  }

  @override
  String get otherAccountOne => 'other account';

  @override
  String get otherAccountMany => 'other accounts';

  @override
  String itemDeleted(Object name) {
    return '\"$name\" deleted';
  }

  @override
  String get undo => 'Undo';

  @override
  String get searchHintNoTags =>
      'Search by description, category, account or debt';

  @override
  String get searchHint => 'Search by description, category, account, tag…';

  @override
  String get clearSearch => 'Clear search';

  @override
  String get all => 'All';

  @override
  String get transfers => 'Transfers';

  @override
  String get allAccounts => 'All accounts';

  @override
  String get allTags => 'All tags';

  @override
  String expensesTotal(Object amount) {
    return 'Expenses $amount';
  }

  @override
  String incomeTotal(Object amount) {
    return 'Income $amount';
  }

  @override
  String totalAmount(Object amount) {
    return 'Total $amount';
  }

  @override
  String get transactionOne => 'transaction';

  @override
  String get transactionMany => 'transactions';

  @override
  String get removeFilter => 'Remove filter';

  @override
  String get noResults => 'No results';

  @override
  String get noTransactions => 'No transactions';

  @override
  String get tryChangingFilters =>
      'Try changing the filters, the account or the search text.';

  @override
  String get noTransactionsThisMonthTapPlus =>
      'There are no transactions this month. Tap + to add one.';

  @override
  String accountLabel(Object name) {
    return 'Account: $name';
  }

  @override
  String get filteredItemOne => 'filtered item';

  @override
  String get filteredItemMany => 'filtered items';

  @override
  String get balance => 'Balance';

  @override
  String get change => 'Change';

  @override
  String get transactionDate => 'Transaction date';

  @override
  String get takePhoto => 'Take a photo';

  @override
  String get chooseFromGallery => 'Choose from gallery';

  @override
  String cannotOpenPhoto(Object error) {
    return 'Could not open the photo: $error';
  }

  @override
  String get receiptNoTotal =>
      'I couldn\'t read the total: enter it yourself, the rest is filled in';

  @override
  String get receiptFilled => 'Filled in from the receipt: check and save';

  @override
  String receiptReadFailed(Object error) {
    return 'Could not read the receipt: $error';
  }

  @override
  String vouchersExceedAmount(Object amount) {
    return 'The vouchers ($amount) exceed the expense amount: vouchers give no change, remove some.';
  }

  @override
  String get chooseFromAndToAccounts =>
      'Choose the source and destination accounts';

  @override
  String get accountsMustDiffer => 'The two accounts must be different';

  @override
  String get enterAmountAboveZero => 'Enter an amount greater than zero';

  @override
  String get deleteTransferQ => 'Delete the transfer?';

  @override
  String get deleteTransactionQ => 'Delete the transaction?';

  @override
  String get cannotBeUndone => 'This cannot be undone.';

  @override
  String get cancel => 'Cancel';

  @override
  String get delete => 'Delete';

  @override
  String debtPaidOffWithThis(Object name) {
    return 'With this payment \"$name\" is paid off';
  }

  @override
  String afterPaymentInstallmentsLeft(Object installments, Object amount) {
    return 'After this payment: $installments, $amount left';
  }

  @override
  String afterPaymentInstallments(Object installments) {
    return 'After this payment: $installments';
  }

  @override
  String afterPaymentLeftOf(Object amount, Object total) {
    return 'After this payment $amount left of $total';
  }

  @override
  String afterPaymentLeft(Object amount) {
    return 'After this payment $amount left';
  }

  @override
  String get editTransfer => 'Edit transfer';

  @override
  String get editTransaction => 'Edit transaction';

  @override
  String get newTransfer => 'New transfer';

  @override
  String get account => 'Account';

  @override
  String get chooseAccount => 'Choose the account';

  @override
  String get category => 'Category';

  @override
  String get chooseCategory => 'Choose a category';

  @override
  String get newFeminine => 'New';

  @override
  String get tags => 'Tags';

  @override
  String get attachments => 'Attachments';

  @override
  String get date => 'Date';

  @override
  String get otherDate => 'Other date';

  @override
  String get description => 'Description';

  @override
  String get hintIncome => 'E.g. November salary';

  @override
  String get hintExpense => 'E.g. Supermarket shopping';

  @override
  String get hintTransfer => 'E.g. Monthly savings';

  @override
  String get transferExplanation =>
      'A transfer moves money between your accounts: it counts as neither income nor expense in reports.';

  @override
  String get saveTransfer => 'Save transfer';

  @override
  String get saveTransaction => 'Save transaction';

  @override
  String get saveChanges => 'Save changes';

  @override
  String get needTwoAccounts => 'You need at least two accounts';

  @override
  String get needTwoAccountsMessage =>
      'To move money, create another account, for example \"Cash\" or \"Savings\".';

  @override
  String get createAccount => 'Create an account';

  @override
  String get from => 'From';

  @override
  String get swap => 'Swap';

  @override
  String fromTo(Object from, Object to) {
    return 'From $from to $to';
  }

  @override
  String get amount => 'Amount';

  @override
  String get expenseKind => 'Expense';

  @override
  String get transfer => 'Transfer';

  @override
  String get newAccount => 'New account';

  @override
  String get readingReceipt => 'Reading the receipt…';

  @override
  String get scanReceipt => 'Scan receipt';

  @override
  String get receiptSentToOpenAi =>
      'The photo is sent to OpenAI to fill in the expense; then you check and save.';

  @override
  String get tapAccountToSeeTransactions =>
      'Tap an account to see its transactions';

  @override
  String get totalNetWorth => 'Total net worth';

  @override
  String sumOfBalances(Object accounts) {
    return 'Sum of the balances of $accounts';
  }

  @override
  String get accountOne => 'account';

  @override
  String get accountMany => 'accounts';

  @override
  String get createAnotherAccountToTransfer =>
      'Create another account to transfer';

  @override
  String get transferAction => 'Transfer';

  @override
  String mealVouchersDetails(Object details) {
    return 'Meal vouchers · $details';
  }

  @override
  String goalReached(Object name) {
    return '$name: reached';
  }

  @override
  String get addReceivedVouchers => 'Add received vouchers';

  @override
  String get editAccount => 'Edit account';

  @override
  String get giveAccountTitle => 'Give the account a name';

  @override
  String get accountNameExists => 'An account with this name already exists';

  @override
  String get invalidAmount => 'Invalid amount';

  @override
  String get preview => 'Preview';

  @override
  String currentBalance(Object amount) {
    return 'Current balance $amount';
  }

  @override
  String get title => 'Name';

  @override
  String get accountNameHint => 'E.g. Current account, Cash, Credit card';

  @override
  String get initialBalance => 'Initial balance';

  @override
  String get initialBalanceHelpNew =>
      'How much is in the account today. Use a minus sign for a credit card or a debt.';

  @override
  String get initialBalanceHelp =>
      'The account balance before all recorded transactions.';

  @override
  String get color => 'Color';

  @override
  String get icon => 'Icon';

  @override
  String get createAccountAction => 'Create account';

  @override
  String get deleteAccount => 'Delete account';

  @override
  String get cannotDelete => 'Cannot delete';

  @override
  String get needOneAccount =>
      'You need at least one account to record transactions on. You can rename this account instead of deleting it.';

  @override
  String get gotIt => 'Got it';

  @override
  String deleteNamedQ(Object name) {
    return 'Delete \"$name\"?';
  }

  @override
  String get accountEmptyZero =>
      'The account has no transactions and its balance is zero.';

  @override
  String theBalanceOf(Object amount) {
    return 'the balance of $amount';
  }

  @override
  String mergeIntoAccount(Object what) {
    return '$what will be merged into the account you choose. Any transfers between the two accounts will be deleted because they would become internal.';
  }

  @override
  String get andSeparator => ' and ';

  @override
  String get mergeAndDelete => 'Merge and delete';

  @override
  String get budgetsAndCategories => 'Budgets and categories';

  @override
  String get newCategory => 'New category';

  @override
  String get expensesTab => 'Expenses';

  @override
  String get noCategories => 'No categories';

  @override
  String get createIncomeCategory =>
      'Create a category to classify your income.';

  @override
  String get createExpenseCategory =>
      'Create a category to classify your expenses.';

  @override
  String get oneTransaction => '1 transaction';

  @override
  String transactionsCount(Object count) {
    return '$count transactions';
  }

  @override
  String get nameTheCategory => 'Give the category a name';

  @override
  String get categoryNameExists => 'A category with this name already exists';

  @override
  String get editCategory => 'Edit category';

  @override
  String get name => 'Name';

  @override
  String get categoryNameHint => 'E.g. Gym';

  @override
  String get monthlyBudgetOptional => 'Monthly budget (optional)';

  @override
  String get noLimit => 'No limit';

  @override
  String get budgetHelper => 'I\'ll warn you when you get close to the limit.';

  @override
  String get createCategory => 'Create category';

  @override
  String get deleteCategory => 'Delete category';

  @override
  String get categoryHasNoTransactions => 'The category has no transactions.';

  @override
  String cannotMoveTransactions(Object name, Object count, Object kind) {
    return '\"$name\" has $count transactions and there is no other $kind category to move them to. Create one and try again.';
  }

  @override
  String get incomeWord => 'income';

  @override
  String get expensesWord => 'expense';

  @override
  String get oneTransactionMoveIt =>
      'There is 1 transaction in this category. Choose where to move it:';

  @override
  String transactionsMoveThem(Object count) {
    return 'There are $count transactions in this category. Choose where to move them:';
  }

  @override
  String get moveAndDelete => 'Move and delete';

  @override
  String get newTag => 'New tag';

  @override
  String get noTags => 'No tags';

  @override
  String get tagsEmptyMessage =>
      'Tags group transactions from different categories, like \"Sardinia holiday\" or \"Home renovation\". Create one here or directly from a transaction.';

  @override
  String get edit => 'Edit';

  @override
  String removeNamed(Object name) {
    return 'Remove $name';
  }

  @override
  String get addTag => 'Add tag';

  @override
  String get tagNameHint => 'E.g. Sardinia holiday';

  @override
  String get searchOrCreateTag => 'Search or create a tag';

  @override
  String createNamed(Object name) {
    return 'Create \"$name\"';
  }

  @override
  String get tagsPickerEmpty =>
      'Tags group transactions from different categories: type a name to create the first one.';

  @override
  String doneWithTags(Object tags) {
    return 'Done · $tags';
  }

  @override
  String get tagOne => 'tag';

  @override
  String get tagMany => 'tags';

  @override
  String get nameTheTag => 'Give the tag a name';

  @override
  String get tagNameExists => 'A tag with this name already exists';

  @override
  String get noTransactionUsesTag => 'No transaction uses this tag.';

  @override
  String tagWillBeRemovedFrom(Object transactions) {
    return 'The tag will be removed from $transactions: the transactions stay.';
  }

  @override
  String get editTag => 'Edit tag';

  @override
  String get createTag => 'Create tag';

  @override
  String get deleteTag => 'Delete tag';

  @override
  String get welcomeToFinancee => 'Welcome to Financee';

  @override
  String get currency => 'Currency';

  @override
  String get savedAmountsNotConverted =>
      'Amounts already saved are not converted';

  @override
  String currencySet(Object name, Object code) {
    return 'Currency set: $name ($code)';
  }

  @override
  String get howAmountsAreShown => 'How all amounts are shown';

  @override
  String exampleAmount(Object amount) {
    return 'Example: $amount';
  }

  @override
  String get loadSampleDataQ => 'Load the sample data?';

  @override
  String get loadSampleDataMessage =>
      'About 170 transactions and transfers from the last six months will be added, plus the \"Cash\" and \"Savings\" accounts if missing. Your data stays as it is.';

  @override
  String get load => 'Load';

  @override
  String sampleTransactionsTransfersAdded(Object count) {
    return 'Added $count sample transactions and transfers';
  }

  @override
  String get deleteAllTransactionsQ => 'Delete all transactions?';

  @override
  String deleteAllTransactionsMessage(Object count) {
    return '$count transactions and all transfers between accounts will be permanently deleted. Accounts, categories, debts and goals stay (debts without payments). If you want to keep them, export a backup first.';
  }

  @override
  String get deleteAll => 'Delete all';

  @override
  String transactionsDeleted(Object count) {
    return 'Deleted $count transactions';
  }

  @override
  String get appearance => 'Appearance';

  @override
  String get chooseTheme => 'Choose the app theme';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get privacy => 'Privacy';

  @override
  String get privacySubtitle =>
      'Balances and accounts covered by •••• until you tap the eye';

  @override
  String get hideBalancesOnStart => 'Hide balances on start';

  @override
  String get hideBalancesOnStartSubtitle =>
      'Monthly balance, net worth and account balances aren\'t shown when you open the app';

  @override
  String get data => 'Data';

  @override
  String get savedOnlyOnDevice => 'Saved only on this device';

  @override
  String savedTransactionsOnDevice(Object transactions) {
    return '$transactions on this device';
  }

  @override
  String get savedTransactionOne => 'saved transaction';

  @override
  String get savedTransactionMany => 'saved transactions';

  @override
  String get loadSampleData => 'Load sample data';

  @override
  String get sixMonthsRealistic => 'Six months of realistic transactions';

  @override
  String get deleteAllTransactions => 'Delete all transactions';

  @override
  String get deleteAllSubtitle =>
      'Accounts, categories, debts and goals aren\'t touched';

  @override
  String get openSourceLicenses => 'Open source licenses';

  @override
  String get versionLabel => 'Financee · version 1.0.0';

  @override
  String get work => 'Work';

  @override
  String get workSubtitle => 'Contract, pay and benefits';

  @override
  String get salaryRalRat => 'Salary: gross and total pay';

  @override
  String get salaryTileEmpty => 'How your pay is made up, with its history';

  @override
  String salaryTileRal(Object title, Object amount) {
    return '$title · Gross $amount';
  }

  @override
  String get organize => 'Organize';

  @override
  String get organizeSubtitle =>
      'Categories, budgets, tags and navigation tabs';

  @override
  String get oneBudgetOverThreshold => '1 budget over the threshold';

  @override
  String budgetsOverThreshold(Object count) {
    return '$count budgets over the threshold';
  }

  @override
  String get budgetsTileSubtitle =>
      'Income and expense categories, monthly spending limits';

  @override
  String get tagsTileSubtitle => 'Group transactions from different categories';

  @override
  String tagsAndOthers(Object names, Object count) {
    return '$names and $count more';
  }

  @override
  String get tabOrder => 'Tab order';

  @override
  String get tabOrderSubtitle =>
      'Hold a tab in the bar and drag it where you want';

  @override
  String get reset => 'Reset';

  @override
  String get language => 'Language';

  @override
  String get languageSubtitle => 'App texts, dates and numbers';

  @override
  String get deviceLanguage => 'Device language';

  @override
  String deviceLanguageNow(Object language) {
    return 'Device language ($language)';
  }

  @override
  String overBy(Object amount) {
    return 'Over by $amount';
  }

  @override
  String remaining(Object amount) {
    return '$amount left';
  }

  @override
  String atThisPaceSpend(Object amount, Object limit) {
    return 'At this pace you will spend $amount of $limit';
  }

  @override
  String amountOf(Object amount, Object total) {
    return '$amount of $total';
  }

  @override
  String get budgetExceeded => 'Budget exceeded';

  @override
  String get withinBudget => 'Within budget';

  @override
  String get willExceedAtPace => 'At this pace you will exceed the budget';

  @override
  String get willStayAtPace => 'At this pace you will stay within the budget';

  @override
  String get add => 'Add';

  @override
  String budgetsOfMonth(Object month) {
    return '$month budgets';
  }

  @override
  String spentOf(Object amount, Object total) {
    return 'Spent $amount of $total';
  }

  @override
  String get budgetAlerts => 'Budget alerts';

  @override
  String get budgetsEmptyMessage =>
      'Set a monthly spending limit for a category: you\'ll see how much you have left and be warned when you get close to the limit.';

  @override
  String get oneBudgetExceeded => '1 budget exceeded';

  @override
  String budgetsExceeded(Object count) {
    return '$count budgets exceeded';
  }

  @override
  String get oneBudgetNearLimit => '1 budget near the limit';

  @override
  String budgetsNearLimit(Object count) {
    return '$count budgets near the limit';
  }

  @override
  String get newBudget => 'New budget';

  @override
  String budgetOf(Object name) {
    return '$name budget';
  }

  @override
  String get limitPerMonth => 'Spending limit for each month.';

  @override
  String get monthlyBudget => 'Monthly budget';

  @override
  String get createBudget => 'Create budget';

  @override
  String get saveBudget => 'Save budget';

  @override
  String get deleteBudget => 'Delete budget';

  @override
  String get budgetAlertsExplanation =>
      'I\'ll warn you when a category reaches this percentage of the budget and when it exceeds it.';

  @override
  String get notifications => 'Notifications';

  @override
  String get alsoOutsideAppNoAmounts =>
      'Also outside the app, with no amounts in the text.';

  @override
  String get notificationsPermissionDenied =>
      'Permission denied: turn on Financee notifications in your phone\'s settings.';

  @override
  String budgetOverMessage(Object name, Object month, Object percent) {
    return '$name: you have exceeded the $month budget ($percent).';
  }

  @override
  String budgetUsedMessage(Object name, Object percent, Object month) {
    return '$name: you have used $percent of the $month budget.';
  }

  @override
  String get budgetChannel => 'Budgets';

  @override
  String get budgetChannelDescription =>
      'Alerts when a category gets close to its budget or exceeds it.';

  @override
  String get budgetAlmostUsed => 'Budget almost used up';

  @override
  String get everyWeek => 'Every week';

  @override
  String get everyMonth => 'Every month';

  @override
  String get every2Months => 'Every 2 months';

  @override
  String get every3Months => 'Every 3 months';

  @override
  String get every6Months => 'Every 6 months';

  @override
  String get everyYear => 'Every year';

  @override
  String get weekly => 'Weekly';

  @override
  String get monthly => 'Monthly';

  @override
  String get bimonthly => 'Every 2 months';

  @override
  String get quarterly => 'Quarterly';

  @override
  String get semiannual => 'Every 6 months';

  @override
  String get yearly => 'Yearly';

  @override
  String get sameDay => 'On the day';

  @override
  String get oneDayBefore => '1 day before';

  @override
  String get oneWeekBefore => 'One week before';

  @override
  String daysBefore(Object count) {
    return '$count days before';
  }

  @override
  String get todayLower => 'today';

  @override
  String get tomorrowLower => 'tomorrow';

  @override
  String get yesterdayLower => 'yesterday';

  @override
  String inDays(Object count) {
    return 'in $count days';
  }

  @override
  String daysAgo(Object count) {
    return '$count days ago';
  }

  @override
  String get dueToday => 'due today';

  @override
  String get dueTomorrow => 'due tomorrow';

  @override
  String dueInDays(Object count) {
    return 'due in $count days';
  }

  @override
  String get recurringExpenseComing => 'Recurring expense coming up';

  @override
  String get recurringExpenses => 'Recurring expenses';

  @override
  String get list => 'List';

  @override
  String get calendar => 'Calendar';

  @override
  String get noRecurringExpenses => 'No recurring expenses';

  @override
  String get recurringEmptyMessage =>
      'Add rent, bills and subscriptions: when they fall due the expense is recorded on its own or after you confirm it, and you can get a reminder a few days before.';

  @override
  String get addRecurringExpense => 'Add recurring expense';

  @override
  String get activeExpenseOne => 'active expense';

  @override
  String get activeExpenseMany => 'active expenses';

  @override
  String aboutPerMonth(Object amount) {
    return 'About $amount a month';
  }

  @override
  String get toConfirm => 'To confirm';

  @override
  String get oneDueArrived => 'One payment is due';

  @override
  String duesArrived(Object count) {
    return '$count payments are due';
  }

  @override
  String get ended => 'Ended';

  @override
  String get noMoreDues => 'No more due dates';

  @override
  String nextDue(Object date, Object when) {
    return 'next $date ($when)';
  }

  @override
  String get debtPaidOff => 'debt paid off';

  @override
  String endedOn(Object date) {
    return 'ended on $date';
  }

  @override
  String get automatic => 'Automatic';

  @override
  String get withConfirmation => 'With confirmation';

  @override
  String debtRemaining(Object name, Object amount) {
    return '$name: $amount left';
  }

  @override
  String get noDuesThisMonth => 'No due dates this month.';

  @override
  String monthDuesTotal(Object amount, Object dues) {
    return '$amount in total over $dues.';
  }

  @override
  String get dueOne => 'payment';

  @override
  String get dueMany => 'payments';

  @override
  String inTotal(Object amount) {
    return '$amount in total.';
  }

  @override
  String get noRecurringThisDay => 'No recurring expenses on this day.';

  @override
  String expenseRecorded(Object name) {
    return '$name: expense recorded';
  }

  @override
  String dueSkipped(Object name, Object date) {
    return '$name: payment of $date skipped';
  }

  @override
  String dueOnAccount(Object weekday, Object date, Object account) {
    return 'Due $weekday $date · $account';
  }

  @override
  String debtPaymentRemaining(Object name, Object amount) {
    return '\nPayment of $name: $amount left';
  }

  @override
  String get amountPaid => 'Amount paid';

  @override
  String get recordExpense => 'Record expense';

  @override
  String get skipThisDue => 'Skip this payment';

  @override
  String get recorded => 'Recorded';

  @override
  String get notRecorded => 'Not recorded';

  @override
  String get recordsItself => 'Records automatically';

  @override
  String get record => 'Record';

  @override
  String get otherAmount => 'Other amount';

  @override
  String get skip => 'Skip';

  @override
  String get recurringCardEmpty =>
      'Rent, bills, subscriptions: add them once and they are recorded when due, with a reminder.';

  @override
  String get viewAllFeminine => 'View all';

  @override
  String andMoreToConfirm(Object count) {
    return 'and $count more to confirm';
  }

  @override
  String get noDuesNext14Days => 'No payments due in the next 14 days.';

  @override
  String get recurringChannelDescription =>
      'Reminders of recurring expense due dates.';

  @override
  String get recordedOneRecurring => 'Recorded 1 recurring expense';

  @override
  String recordedRecurring(Object count) {
    return 'Recorded $count recurring expenses';
  }

  @override
  String get firstDue => 'First due date';

  @override
  String get lastDueBy => 'Last due date by';

  @override
  String get writeDescription => 'Write a description';

  @override
  String get endBeforeStart => 'The end can\'t be before the start';

  @override
  String get notificationsNotAllowedReminder =>
      'Notifications not allowed: turn them on in your phone\'s settings to get the reminder.';

  @override
  String get deleteRecurringMessage =>
      'No more expenses will be created for the next due dates. Expenses already recorded stay among the transactions.';

  @override
  String get newRecurringExpense => 'New recurring expense';

  @override
  String get editRecurringExpense => 'Edit recurring expense';

  @override
  String get recurringNameHint => 'E.g. Rent, Electricity bill, Netflix';

  @override
  String get expectedAmountHelp =>
      'The expected amount: when confirming a payment you can change it (e.g. a higher bill).';

  @override
  String get linkedDebt => 'Linked debt';

  @override
  String get noneMasculine => 'None';

  @override
  String get linkDebtHelp =>
      'If it is a loan installment or a repayment, link it: each recorded payment reduces the debt.';

  @override
  String linkedDebtPaidOff(Object name) {
    return '$name is paid off: there are no more due dates.';
  }

  @override
  String linkedDebtHelp(Object name, Object amount) {
    return 'Each recorded payment is a payment of $name ($amount left). When it is paid off, the due dates stop on their own.';
  }

  @override
  String get frequency => 'Frequency';

  @override
  String get endOptional => 'End (optional)';

  @override
  String get noneFeminine => 'None';

  @override
  String get removeEnd => 'Remove the end';

  @override
  String get noDuesFromToday => 'No due dates from today on.';

  @override
  String nextDueDate(Object weekday, Object date) {
    return 'Next due date: $weekday $date.';
  }

  @override
  String get recordPastDueToo => 'Also record the past payment';

  @override
  String recordPastDuesToo(Object count) {
    return 'Also record the $count past payments';
  }

  @override
  String get leaveOffIfAlreadyEntered =>
      'If you have already entered them as transactions, leave it off.';

  @override
  String get onDueDate => 'When due';

  @override
  String get askConfirmation => 'Ask for confirmation';

  @override
  String get recordAutomatically => 'Record automatically';

  @override
  String get autoRecordHelp =>
      'The expense is added to the transactions on its own on the due date (or the first time you open the app after).';

  @override
  String get confirmRecordHelp =>
      'The payment appears among those to confirm: you record it with a tap, changing the amount if needed, or skip it.';

  @override
  String get reminder => 'Reminder';

  @override
  String reminderAtHour(Object hour) {
    return 'A notification at $hour in the morning.';
  }

  @override
  String get notificationsOnApps =>
      'Notifications arrive on the Android and iPhone app.';

  @override
  String get createRecurringExpense => 'Create recurring expense';

  @override
  String get deleteRecurringExpense => 'Delete recurring expense';

  @override
  String installmentsPaidOne(Object paid, Object total) {
    return '$paid of $total installments paid';
  }

  @override
  String installmentsPaidMany(Object paid, Object total) {
    return '$paid of $total installments paid';
  }

  @override
  String paidOffInstallments(Object count) {
    return 'Paid off · $count installments';
  }

  @override
  String paidOffPayments(Object payments) {
    return 'Paid off · $payments';
  }

  @override
  String get paymentOne => 'payment';

  @override
  String get paymentMany => 'payments';

  @override
  String installmentsRemaining(Object installments, Object amount) {
    return '$installments · $amount left';
  }

  @override
  String remainingOf(Object amount, Object total) {
    return '$amount left of $total';
  }

  @override
  String get debts => 'Debts';

  @override
  String get debtsSubtitleEmpty => 'Loans and installments to repay';

  @override
  String get allPaidOff => 'All paid off';

  @override
  String remainingToRepay(Object amount) {
    return '$amount left to repay';
  }

  @override
  String get newDebt => 'New debt';

  @override
  String get debtsEmptyMessage =>
      'Create a debt (e.g. a loan) and link the expenses you repay it with: you\'ll see how much is left to pay it off.';

  @override
  String get paidOff => 'Paid off';

  @override
  String installmentsLeft(Object installments) {
    return '$installments left';
  }

  @override
  String get installmentOne => 'installment';

  @override
  String get installmentMany => 'installments';

  @override
  String get nameTheDebt => 'Give the debt a name';

  @override
  String get enterInstallmentAmount => 'Enter the installment amount';

  @override
  String get enterInstallmentCount =>
      'Enter how many installments there are in total';

  @override
  String get cannotExceedTotalInstallments =>
      'They can\'t be more than the total installments';

  @override
  String get editDebt => 'Edit debt';

  @override
  String get totalAmountLabel => 'Total amount';

  @override
  String get inInstallments => 'In installments';

  @override
  String get installmentsDebtHelp =>
      'For loans and financing: enter the installment, how many there are and how many you\'ve already paid. Each linked expense pays the next installments. Interest isn\'t calculated: the total is installment × number of installments.';

  @override
  String get amountDebtHelp =>
      'For purchases split into a few installments, like PayPal in 3 or Klarna, or for money to give back to someone: enter the total and each linked expense reduces it.';

  @override
  String get installmentDebtNameHint =>
      'E.g. Car loan, Mortgage, Sofa financing';

  @override
  String get amountDebtNameHint => 'E.g. PayPal in 3, Klarna, Money from Mark';

  @override
  String get installmentAmount => 'Installment amount';

  @override
  String get installmentCount => 'Number of installments';

  @override
  String get installmentCountHint => 'E.g. 60';

  @override
  String get installmentsAlreadyPaid => 'Installments already paid';

  @override
  String get alreadyPaidHelp =>
      'Installments already paid are the ones settled before recording them here: they count as repaid.';

  @override
  String get amountToRepay => 'Amount to repay';

  @override
  String get amountToRepayHelp =>
      'How much you have to repay in total. Each expense you link to the debt reduces it, until it is paid off.';

  @override
  String get createDebt => 'Create debt';

  @override
  String debtTotalAllPaid(Object total, Object count) {
    return 'Total $total: all $count installments are already paid, the debt will be paid off.';
  }

  @override
  String debtTotalSummary(
    Object total,
    Object paid,
    Object left,
    Object installments,
  ) {
    return 'Total $total$paid. $left left in $installments.';
  }

  @override
  String alreadyPaidAmount(Object amount) {
    return ', $amount already paid';
  }

  @override
  String get debtHasNoPayments => 'The debt has no linked payments.';

  @override
  String get linkedPaymentStays =>
      'The linked payment stays among the transactions, without a debt.';

  @override
  String linkedPaymentsStay(Object count) {
    return 'The $count linked payments stay among the transactions, without a debt.';
  }

  @override
  String get debtNotFound => 'Debt not found';

  @override
  String get maybeDeleted => 'It may have been deleted.';

  @override
  String get deleteDebt => 'Delete debt';

  @override
  String get recordPayment => 'Record a payment';

  @override
  String get recurringExpense => 'Recurring expense';

  @override
  String get debtPaidOffDuesStopped =>
      'Debt paid off: the payments have stopped';

  @override
  String paidOffOnDate(Object date) {
    return 'Paid off on $date by paying each installment';
  }

  @override
  String get eachDueIsPayment => 'Each recorded due date is a payment';

  @override
  String get remainingAfterEachPayment =>
      'How much was left after each payment';

  @override
  String get payments => 'Payments';

  @override
  String get noLinkedPayments => 'No linked payments';

  @override
  String paymentsLastOn(Object payments, Object date) {
    return '$payments · last on $date';
  }

  @override
  String get noPayments => 'No payments';

  @override
  String get noPaymentsMessage =>
      'Record a payment from here or, when you enter an expense, choose this debt.';

  @override
  String get debtPaidOffTitle => 'Debt paid off';

  @override
  String get remainingLabel => 'Remaining';

  @override
  String get allRepaid => 'All repaid';

  @override
  String get repaid => 'Repaid';

  @override
  String get debtTotal => 'Debt total';

  @override
  String get installment => 'Installment';

  @override
  String get installmentsPaid => 'Installments paid';

  @override
  String countOfTotal(Object count, Object total) {
    return '$count of $total';
  }

  @override
  String get recordedPayments => 'Recorded payments';

  @override
  String paidBeforeRecording(Object installments) {
    return '$installments before recording the payments here.';
  }

  @override
  String get paidInstallmentOne => 'installment paid';

  @override
  String get paidInstallmentMany => 'installments paid';

  @override
  String overpaidBy(Object amount) {
    return 'You paid $amount more than the debt total.';
  }

  @override
  String get overpaid => 'You paid more than the debt total.';

  @override
  String get goalReachedTitle => 'Goal reached';

  @override
  String deadlinePassedOn(Object date) {
    return 'Deadline passed on $date';
  }

  @override
  String onTrackFor(Object date) {
    return 'On track for $date';
  }

  @override
  String atCurrentPace(Object when) {
    return 'At the current pace: $when';
  }

  @override
  String behindFor(Object date) {
    return 'Behind for $date';
  }

  @override
  String get balanceStalled => 'Balance flat in recent months';

  @override
  String get noDeadline => 'No deadline';

  @override
  String byDate(Object date) {
    return 'By $date';
  }

  @override
  String goalReachedExtra(Object amount) {
    return 'Goal reached, with $amount extra. You can raise it or create a new one.';
  }

  @override
  String get goalReachedRaise =>
      'Goal reached! You can raise it or create a new one.';

  @override
  String goalOverdueVisible(Object date, Object amount) {
    return 'The $date deadline has passed and $amount is still missing. You can move it by editing the goal.';
  }

  @override
  String goalOverdueHidden(Object date) {
    return 'The $date deadline has passed. You can move it by editing the goal.';
  }

  @override
  String goalOnTrackVisible(
    Object date,
    Object needed,
    Object pace,
    Object when,
  ) {
    return 'You\'re on track: to get there by $date you need $needed a month and over the last 3 months you\'ve put aside $pace on average$when.';
  }

  @override
  String goalWhenAtPace(Object when) {
    return ' (at the current pace you get there in $when)';
  }

  @override
  String goalOnTrackHidden(Object date, Object when) {
    return 'You\'re on track to get there by $date$when.';
  }

  @override
  String goalPaceVisible(Object pace, Object when) {
    return 'Over the last 3 months you\'ve put aside $pace a month on average: at this pace you reach it in $when.';
  }

  @override
  String goalPaceHidden(Object when) {
    return 'At this pace you reach it in $when.';
  }

  @override
  String goalBehindVisible(
    Object date,
    Object needed,
    Object pace,
    Object when,
  ) {
    return 'To get there by $date you need $needed a month, but over the last 3 months you\'ve put aside $pace on average$when.';
  }

  @override
  String goalWhenThisPace(Object when) {
    return ': at this pace you get there in $when';
  }

  @override
  String goalBehindHidden(Object date, Object when) {
    return 'At the current pace you won\'t get there by $date$when.';
  }

  @override
  String goalWhenShort(Object when) {
    return ' (you get there in $when)';
  }

  @override
  String get goalStalled =>
      'The account balance hasn\'t grown over the last 3 months.';

  @override
  String goalStalledNeeded(Object date, Object needed) {
    return 'The account balance hasn\'t grown over the last 3 months: to get there by $date you need $needed a month.';
  }

  @override
  String goalUnknownMissing(Object amount) {
    return '$amount to go. After a few weeks of transactions you\'ll see the pace you\'re saving at.';
  }

  @override
  String goalNeededPerMonth(Object date, Object needed) {
    return 'To get there by $date you need $needed a month.';
  }

  @override
  String get goalAfterFewWeeks =>
      'After a few weeks of transactions you\'ll see the pace you\'re saving at.';

  @override
  String deadlineDate(Object date) {
    return 'Deadline: $date.';
  }

  @override
  String accountBalanceOfTarget(Object account, Object amount, Object total) {
    return '$account · $amount of $total';
  }

  @override
  String get savingsGoals => 'Savings goals';

  @override
  String get goalsSubtitleEmpty => 'A target for an account\'s balance';

  @override
  String get allReached => 'All reached';

  @override
  String goalsToReach(Object count, Object reached) {
    return '$count to reach$reached';
  }

  @override
  String get reachedOne => 'reached';

  @override
  String get reachedMany => 'reached';

  @override
  String get newGoal => 'New goal';

  @override
  String get goalsEmptyMessage =>
      'Give an account a goal (e.g. €5,000 in \"Savings\" by the end of the year): you\'ll see how much is left, how much to put aside each month and whether you\'re on track.';

  @override
  String get oneToReach => '1 to reach';

  @override
  String countToReach(Object count) {
    return '$count to reach';
  }

  @override
  String get byWhenReach => 'When do you want to reach it by?';

  @override
  String get nameTheGoal => 'Give the goal a name';

  @override
  String get newSavingsGoal => 'New savings goal';

  @override
  String get editGoal => 'Edit goal';

  @override
  String get chooseGoalAccount =>
      'Choose the account where you put money aside: its balance is how much you\'ve already saved.';

  @override
  String get chooseAnAccount => 'Choose an account';

  @override
  String get allAccountsHaveGoal => 'All accounts already have a goal';

  @override
  String get createDedicatedAccount =>
      'Create a dedicated account, for example \"Savings\" or \"Holidays\", and link the new goal there.';

  @override
  String get goalNameHint => 'E.g. Emergency fund, Holidays, New car';

  @override
  String get balanceToReach => 'Balance to reach';

  @override
  String get deadlineOptional => 'Deadline (optional)';

  @override
  String get chooseDate => 'Choose a date';

  @override
  String get createGoal => 'Create goal';

  @override
  String alreadyOnAccount(Object account, Object amount) {
    return 'There is already $amount in \"$account\".';
  }

  @override
  String balanceCountsForGoal(Object account) {
    return 'The balance of \"$account\" already counts towards the goal.';
  }

  @override
  String goalAlreadyReachedWith(Object amount, Object account) {
    return 'With $amount in \"$account\" the goal is already reached.';
  }

  @override
  String get goalAlreadyReachedCurrent =>
      'With the current balance the goal is already reached.';

  @override
  String aboutPerMonthUntil(Object amount, Object date) {
    return ': about $amount a month until $date';
  }

  @override
  String alreadyHaveMissing(Object amount, Object missing, Object perMonth) {
    return 'You already have $amount, $missing to go$perMonth.';
  }

  @override
  String get currentBalanceCountsForGoal =>
      'The account\'s current balance already counts towards the goal.';

  @override
  String accountAndTransactionsStay(Object account) {
    return 'The \"$account\" account and its transactions stay.';
  }

  @override
  String get goalNotFound => 'Goal not found';

  @override
  String get deleteGoal => 'Delete goal';

  @override
  String get addMoney => 'Add money';

  @override
  String get balanceTrend => 'Balance trend';

  @override
  String balanceTrendSubtitle(Object account) {
    return '\"$account\" over the last year, with the goal line';
  }

  @override
  String amountPerMonth(Object amount) {
    return '$amount a month';
  }

  @override
  String accountReached(Object account) {
    return '$account · reached';
  }

  @override
  String accountPutAside(Object account) {
    return '$account · put aside';
  }

  @override
  String get goal => 'Goal';

  @override
  String get toGo => 'To go';

  @override
  String get deadline => 'Deadline';

  @override
  String get needed => 'Needed';

  @override
  String get paceLast3Months => 'Pace (last 3 months)';

  @override
  String goalAmount(Object amount) {
    return 'Goal $amount';
  }

  @override
  String balanceAmount(Object amount) {
    return 'Balance $amount';
  }

  @override
  String vouchersCount(Object count) {
    return '$count vouchers';
  }

  @override
  String get voucherOne => 'voucher';

  @override
  String get voucherMany => 'vouchers';

  @override
  String get mealVoucherAccountReady =>
      '\"Meal vouchers\" account ready: add the vouchers you have and use them in expenses';

  @override
  String get addVouchers => 'Add vouchers';

  @override
  String get mealVoucherAccount => 'Meal voucher account';

  @override
  String get noneDisableVouchers => 'None: turn off vouchers';

  @override
  String get accountAndTransactionsStayShort =>
      'The account and its transactions stay';

  @override
  String vouchersDisabled(Object name) {
    return 'Meal vouchers turned off. \"$name\" stays among your accounts.';
  }

  @override
  String get mealVouchers => 'Meal vouchers';

  @override
  String get mealVouchersSubtitleOff =>
      'Manage them as an account and use them to pay part of your expenses';

  @override
  String get mealVouchersSubtitleOn =>
      'In expenses you can pay part with vouchers';

  @override
  String get voucherValue => 'Voucher value';

  @override
  String get voucherValueSubtitle => 'Used to count vouchers in expenses';

  @override
  String get enableMealVouchers => 'Turn on meal vouchers';

  @override
  String get enableMealVouchersSubtitle =>
      'Create the \"Meal vouchers\" account to load the vouchers you receive';

  @override
  String voucherAccountNamed(Object name) {
    return 'Voucher account: $name';
  }

  @override
  String get addReceivedVouchersSubtitle =>
      'E.g. the month\'s vouchers: they go into the account as income';

  @override
  String get enterValueAboveZero => 'Enter a value greater than zero';

  @override
  String get singleVoucherValue => 'How much a single meal voucher is worth';

  @override
  String get save => 'Save';

  @override
  String get dateVouchersReceived => 'Date you received the vouchers';

  @override
  String vouchersAddedTo(Object vouchers, Object amount, Object account) {
    return 'Added $vouchers ($amount) to \"$account\"';
  }

  @override
  String get vouchersReceived => 'Vouchers received';

  @override
  String get enableVouchersFirst =>
      'Turn on meal vouchers in the settings first.';

  @override
  String vouchersGoIntoAccount(Object account) {
    return 'They go into the \"$account\" account as income in the Meal vouchers category.';
  }

  @override
  String totalEach(Object total, Object each) {
    return '$total · $each each';
  }

  @override
  String vouchersOfMonthHint(Object month) {
    return 'E.g. $month vouchers';
  }

  @override
  String addCountVouchers(Object vouchers) {
    return 'Add $vouchers';
  }

  @override
  String get oneVoucherLess => 'One voucher less';

  @override
  String get oneVoucherMore => 'One voucher more';

  @override
  String get payPartlyWithVouchers => 'Pay partly with vouchers';

  @override
  String available(Object count) {
    return 'Available: $count';
  }

  @override
  String useMax(Object count) {
    return 'Use the maximum: $count';
  }

  @override
  String get accountChosenAbove => 'Account chosen above';

  @override
  String allPaidWithVouchers(Object account) {
    return 'The whole expense is paid with vouchers: it will be recorded on the \"$account\" account.';
  }

  @override
  String onlyVouchersLeft(Object count) {
    return 'The account only has $count: the voucher balance will go below zero.';
  }

  @override
  String get moreVouchersThanAvailable =>
      'You\'re using more vouchers than are available: the balance will go below zero.';

  @override
  String vouchersCoverageEmpty(Object month) {
    return 'How much of $month expenses you cover with vouchers';
  }

  @override
  String vouchersCoverageTotal(Object amount, Object month) {
    return '$amount in vouchers in $month · tap a category for the percentage';
  }

  @override
  String noVoucherExpensesInMonth(Object month) {
    return 'In $month you didn\'t pay any expenses with meal vouchers.';
  }

  @override
  String get youSpentPrefix => 'You spent ';

  @override
  String get ofWhichInfix => ' of which ';

  @override
  String get inMealVouchersSuffix => ' in meal vouchers';

  @override
  String shareCoveredByVouchers(Object category) {
    return 'of $category spending covered by vouchers';
  }

  @override
  String vouchersLegend(Object amount, Object count) {
    return 'Vouchers $amount ($count)';
  }

  @override
  String fromAccountsLegend(Object amount) {
    return 'From accounts $amount';
  }

  @override
  String get endOfMonth => 'At month end';

  @override
  String get inOneMonth => 'In 1 month';

  @override
  String inMonths(Object count) {
    return 'In $count months';
  }

  @override
  String get byMonthEnd => 'by the end of the month';

  @override
  String atEndOf(Object month) {
    return 'at the end of $month';
  }

  @override
  String accountMayGoNegative(Object account, Object when) {
    return 'The \"$account\" account could go below zero $when';
  }

  @override
  String balanceMayGoNegative(Object when) {
    return 'The balance could go below zero $when';
  }

  @override
  String get balanceForecast => 'Balance forecast';

  @override
  String get noAccount => 'No accounts';

  @override
  String get addAccountForForecast => 'Add an account to see the forecast.';

  @override
  String get forecastTrendSubtitle => 'Actual month-end balance and forecast';

  @override
  String get actual => 'Actual';

  @override
  String get forecasted => 'Forecast';

  @override
  String atEndOfCapital(Object month) {
    return 'At the end of $month';
  }

  @override
  String todayAmountChange(Object amount, Object change) {
    return 'Today $amount · $change';
  }

  @override
  String todayAmount(Object amount) {
    return 'Today $amount';
  }

  @override
  String endOfMonthYear(Object month, Object year) {
    return 'End of $month $year';
  }

  @override
  String endOfMonthYearForecast(Object month, Object year) {
    return 'End of $month $year (forecast)';
  }

  @override
  String get perAccount => 'By account';

  @override
  String perAccountSubtitle(Object month, Object count) {
    return 'Today, at the end of $month and in $count months';
  }

  @override
  String amountInMonths(Object amount, Object count) {
    return '$amount in $count months';
  }

  @override
  String get upcomingDues => 'Upcoming payments';

  @override
  String upcomingDuesSubtitle(Object month) {
    return 'Recurring expenses and future transactions until the end of $month';
  }

  @override
  String get noDues => 'No payments due.';

  @override
  String get toPay => 'To pay';

  @override
  String andMore(Object count) {
    return 'and $count more';
  }

  @override
  String get howItIsCalculated => 'How it is calculated';

  @override
  String get noFullMonth => 'No full month recorded: only due payments count';

  @override
  String get everyMonthLastFull => 'Each month, based on the last full month';

  @override
  String everyMonthAverage(Object count) {
    return 'Each month, on average over the last $count full months';
  }

  @override
  String get variableExpenses => 'Variable expenses';

  @override
  String get perMonth => 'Per month';

  @override
  String get variableExpensesByCategory => 'Variable expenses by category';

  @override
  String get forecastExplanation =>
      'It\'s an estimate: recurring expenses and future-dated transactions fall on their own day (those linked to a debt stop when it is paid off); income, other expenses and transfers between accounts follow the average of recent months. In the current month only the part still missing from the average is counted.';

  @override
  String atEndOfAmount(Object month, Object amount) {
    return 'At the end of $month: $amount';
  }

  @override
  String get choosePeriod => 'Choose the period';

  @override
  String get apply => 'Apply';

  @override
  String get month => 'Month';

  @override
  String get year => 'Year';

  @override
  String get range => 'Range';

  @override
  String get changePeriod => 'Change period';

  @override
  String get expensesByCategory => 'Expenses by category';

  @override
  String get noExpensesInPeriod => 'No expenses in the period.';

  @override
  String get incomeByCategory => 'Income by category';

  @override
  String get noIncomeInPeriod => 'No income in the period.';

  @override
  String get monthlyTrend => 'Monthly trend';

  @override
  String get saved => 'Saved';

  @override
  String get inNegative => 'In the red';

  @override
  String get savingsRateLabel => 'Savings rate';

  @override
  String get noIncome => 'No income';

  @override
  String get ofIncome => 'of income';

  @override
  String get avgDailyExpense => 'Average daily spending';

  @override
  String transactionsAverage(Object transactions, Object amount) {
    return '$transactions · average $amount';
  }

  @override
  String get byTag => 'By tag';

  @override
  String get multiTagCountsInEach =>
      'A transaction with several tags counts in each';

  @override
  String get monthByMonth => 'Month by month';

  @override
  String exportFailed(Object error) {
    return 'Export failed: $error';
  }

  @override
  String get exportCsv => 'Export to CSV';

  @override
  String exportSubtitle(Object period, Object items) {
    return '$period · $items · ready for Excel, Numbers and Google Sheets';
  }

  @override
  String get itemOne => 'item';

  @override
  String get itemMany => 'items';

  @override
  String get fullReport => 'Full report';

  @override
  String get fullReportSubtitle =>
      'Summary with explanations, account balances, totals by category, monthly trend, transfers and all transactions with running balance.';

  @override
  String get transactionsOnly => 'Transactions only';

  @override
  String get transactionsOnlySubtitle =>
      'One row per transaction with account and positive or negative amount: ideal for filters and pivot tables.';

  @override
  String get noTransactionsToExport =>
      'There are no transactions to export in this period.';

  @override
  String netWorthFromTo(Object from, Object to) {
    return 'Net worth from $from to $to';
  }

  @override
  String get unchanged => 'unchanged';

  @override
  String yearLabel(Object year) {
    return 'Year $year';
  }

  @override
  String fileShared(Object name) {
    return 'File shared: $name';
  }

  @override
  String get shareCancelled => 'Sharing cancelled';

  @override
  String fileReady(Object name) {
    return 'File ready: $name';
  }

  @override
  String downloadStarted(Object name) {
    return 'Download started: $name';
  }

  @override
  String get csvTitle => 'PERSONAL FINANCE REPORT';

  @override
  String get csvPeriod => 'Period';

  @override
  String get csvFrom => 'From';

  @override
  String get csvTo => 'To';

  @override
  String get csvGeneratedOn => 'Generated on';

  @override
  String get csvSummary => 'SUMMARY';

  @override
  String get csvItem => 'Item';

  @override
  String get csvValue => 'Value';

  @override
  String get csvExplanation => 'Explanation';

  @override
  String csvTotalIncome(Object symbol) {
    return 'Total income ($symbol)';
  }

  @override
  String csvTotalExpenses(Object symbol) {
    return 'Total expenses ($symbol)';
  }

  @override
  String csvPeriodBalance(Object symbol) {
    return 'Period balance ($symbol)';
  }

  @override
  String csvYouSaved(Object amount) {
    return 'You put aside $amount';
  }

  @override
  String csvYouOverspent(Object amount) {
    return 'You spent $amount more than you took in';
  }

  @override
  String get notAvailable => 'n/a';

  @override
  String get csvNoIncomeInPeriod => 'No income in the period';

  @override
  String get csvShareNotSpent => 'Share of income not spent';

  @override
  String csvDailyAverage(Object symbol) {
    return 'Average daily spending ($symbol)';
  }

  @override
  String csvExpensesDividedBy(Object days) {
    return 'Expenses divided by $days';
  }

  @override
  String csvBiggestExpense(Object symbol) {
    return 'Biggest expense ($symbol)';
  }

  @override
  String csvBiggestDetail(
    Object title,
    Object category,
    Object account,
    Object date,
  ) {
    return '$title ($category, $account) on $date';
  }

  @override
  String get csvTopCategory => 'Top spending category';

  @override
  String csvTopShare(Object percent, Object amount) {
    return '$percent of expenses ($amount)';
  }

  @override
  String csvTransfersBetween(Object symbol) {
    return 'Transfers between accounts ($symbol)';
  }

  @override
  String csvTransfersExplanation(Object transfers) {
    return '$transfers: they move money between your accounts, they are neither income nor expenses';
  }

  @override
  String get transferOne => 'transfer';

  @override
  String get transferMany => 'transfers';

  @override
  String get csvAccounts => 'ACCOUNTS';

  @override
  String csvStartBalance(Object symbol) {
    return 'Balance at period start ($symbol)';
  }

  @override
  String csvIncome(Object symbol) {
    return 'Income ($symbol)';
  }

  @override
  String csvExpenses(Object symbol) {
    return 'Expenses ($symbol)';
  }

  @override
  String csvNetTransfers(Object symbol) {
    return 'Net transfers ($symbol)';
  }

  @override
  String csvEndBalance(Object symbol) {
    return 'Balance at period end ($symbol)';
  }

  @override
  String csvChange(Object symbol) {
    return 'Change ($symbol)';
  }

  @override
  String get csvTotalNetWorth => 'TOTAL (net worth)';

  @override
  String get csvExpensesByCategory => 'EXPENSES BY CATEGORY';

  @override
  String get expensesWordCsv => 'expenses';

  @override
  String get csvIncomeByCategory => 'INCOME BY CATEGORY';

  @override
  String get csvByTag => 'BY TAG';

  @override
  String get csvTag => 'Tag';

  @override
  String get csvTransactionCount => 'No. of transactions';

  @override
  String get csvMainCategories => 'Main categories';

  @override
  String get csvMonthlyTrend => 'MONTHLY TREND';

  @override
  String csvMonthBalance(Object symbol) {
    return 'Month balance ($symbol)';
  }

  @override
  String csvCumulativeBalance(Object symbol) {
    return 'Cumulative balance ($symbol)';
  }

  @override
  String get csvTransfersSection => 'TRANSFERS BETWEEN ACCOUNTS';

  @override
  String get csvDay => 'Day';

  @override
  String get csvToAccount => 'To';

  @override
  String csvAmount(Object symbol) {
    return 'Amount ($symbol)';
  }

  @override
  String get csvTotal => 'TOTAL';

  @override
  String get csvTransactionDetail => 'TRANSACTION DETAIL';

  @override
  String get csvType => 'Type';

  @override
  String csvIncomeOne(Object symbol) {
    return 'Income ($symbol)';
  }

  @override
  String csvExpenseOne(Object symbol) {
    return 'Expense ($symbol)';
  }

  @override
  String csvRunningBalance(Object symbol) {
    return 'Running balance ($symbol)';
  }

  @override
  String get csvNoTransactionsInPeriod => 'No transactions in the period';

  @override
  String get csvTransferOut => 'Outgoing transfer';

  @override
  String get csvTransferIn => 'Incoming transfer';

  @override
  String csvTotalSymbol(Object symbol) {
    return 'Total ($symbol)';
  }

  @override
  String csvShareOf(Object noun) {
    return '% of $noun';
  }

  @override
  String csvAverageAmount(Object symbol) {
    return 'Average amount ($symbol)';
  }

  @override
  String get reportFileName => 'finance_report';

  @override
  String get transactionsFileName => 'transactions';

  @override
  String get everyDay => 'Every day';

  @override
  String get backupNotFinancee => 'The file is not a Financee backup.';

  @override
  String get backupDamaged => 'The backup is incomplete or damaged.';

  @override
  String get backupTooNew =>
      'The backup was created with a newer version of Financee: update the app to restore it.';

  @override
  String get backupNoAccounts => 'The backup doesn\'t contain any accounts.';

  @override
  String backupInvalidRefs(Object count) {
    return 'The backup contains $count invalid references: no data was changed.';
  }

  @override
  String backupFailed(Object error) {
    return 'Backup failed: $error';
  }

  @override
  String get backup => 'Backup';

  @override
  String get backupCardSubtitle =>
      'Your data is saved only on this device (on the web, in this browser): a backup keeps it safe';

  @override
  String get noBackupYet => 'You haven\'t made a backup yet';

  @override
  String lastBackupOn(Object date) {
    return 'Last backup on $date';
  }

  @override
  String get exportBackup => 'Export backup';

  @override
  String get exportBackupSubtitle =>
      'A .json file with accounts, transactions, categories, debts and goals: keep it on Drive, on your PC or on a USB stick';

  @override
  String get restoreFromBackup => 'Restore from a backup';

  @override
  String get restoreFromBackupSubtitle =>
      'Replaces all data with the data in the file, after a preview';

  @override
  String get includeAttachments => 'Include attachments';

  @override
  String attachmentsSize(Object attachments, Object size, Object note) {
    return '$attachments, $size$note';
  }

  @override
  String get attachmentOne => 'attachment';

  @override
  String get attachmentMany => 'attachments';

  @override
  String get withoutRestoreNoAttachments =>
      ': without them, a restore won\'t bring them back';

  @override
  String get autoBackup => 'Automatic backup';

  @override
  String autoBackupSubtitle(Object location) {
    return 'Each time you open the app, if it is time, it saves on its own to $location';
  }

  @override
  String get howOften => 'How often';

  @override
  String get keepYourDataSafe => 'Keep your data safe';

  @override
  String get timeForNewBackup => 'It\'s time for a new backup';

  @override
  String get backupReminderFirst =>
      'Your data is saved only on this device: if you clear the browser or change phone you lose it. Export a backup and keep it safe.';

  @override
  String backupReminderAgain(Object date) {
    return 'The last backup is from $date. Export a new one so you don\'t lose the transactions recorded since then.';
  }

  @override
  String get later => 'Later';

  @override
  String get financeeBackup => 'Financee backup';

  @override
  String cannotReadFile(Object error) {
    return 'Could not read the file: $error';
  }

  @override
  String get replaceAllDataQ => 'Replace all data?';

  @override
  String replaceAllDataMessage(Object date, Object after) {
    return 'Current accounts, transactions, transfers, categories, debts and goals will be replaced by those in the backup from $date.$after';
  }

  @override
  String get currentBackupFirst =>
      ' A backup of the current data will be downloaded first.';

  @override
  String get currentDataUnrecoverable =>
      ' The current data can\'t be recovered.';

  @override
  String get replaceData => 'Replace the data';

  @override
  String get currentBackupNotSaved =>
      'The backup of the current data was not saved: restore cancelled, no data was changed.';

  @override
  String restoreFailed(Object error) {
    return 'Restore failed, no data was changed: $error';
  }

  @override
  String get chooseBackup => 'Choose a backup';

  @override
  String get chooseBackupMessage =>
      'Select a financee-backup-….json file created with \"Export backup\". Before replacing the data you\'ll see what it contains.';

  @override
  String get chooseFile => 'Choose the file';

  @override
  String get allDataReplaced =>
      'All current data will be replaced by the backup\'s data: it isn\'t added, it replaces it.';

  @override
  String get downloadCurrentFirst =>
      'First download a backup of the current data';

  @override
  String get downloadCurrentFirstSubtitle =>
      'So you can go back if you chose the wrong file';

  @override
  String get restoreTheBackup => 'Restore the backup';

  @override
  String createdOnAt(Object date, Object time) {
    return 'Created on $date at $time';
  }

  @override
  String get changeAction => 'Change';

  @override
  String get categoryOne => 'category';

  @override
  String get categoryMany => 'categories';

  @override
  String get debtOne => 'debt';

  @override
  String get debtMany => 'debts';

  @override
  String get goalOne => 'goal';

  @override
  String get goalMany => 'goals';

  @override
  String get recurringExpenseOne => 'recurring expense';

  @override
  String get recurringExpenseMany => 'recurring expenses';

  @override
  String get noTransactionsInBackup => 'No transactions in the backup.';

  @override
  String transactionsFromTo(Object from, Object to) {
    return 'Transactions from $from to $to.';
  }

  @override
  String nowInApp(Object accounts, Object transactions) {
    return 'Now in the app: $accounts and $transactions.';
  }

  @override
  String get backupNoAttachmentsOne =>
      'The backup doesn\'t contain attachments: the current one will be deleted.';

  @override
  String backupNoAttachmentsMany(Object count) {
    return 'The backup doesn\'t contain attachments: the current $count will be deleted.';
  }

  @override
  String get backupRestored => 'Backup restored';

  @override
  String backupRestoredMessage(
    Object date,
    Object accounts,
    Object transactions,
    Object transfers,
  ) {
    return 'The app now contains the data from $date: $accounts, $transactions and $transfers.';
  }

  @override
  String get done => 'Done';

  @override
  String autoBackupLocationAndroid(Object folder) {
    return 'Downloads → $folder';
  }

  @override
  String autoBackupLocationIos(Object folder) {
    return 'Files app → On My iPhone/iPad → $folder';
  }

  @override
  String autoBackupSavedIn(Object folder) {
    return 'Automatic backup saved in $folder';
  }

  @override
  String get autoBackupNeedsAndroid10 =>
      'Automatic backup failed (needs Android 10 or later)';

  @override
  String autoBackupFailed(Object error) {
    return 'Automatic backup failed: $error';
  }

  @override
  String get notAvailableOnWeb => 'Not available on the web';

  @override
  String get attachPdf => 'Attach a PDF';

  @override
  String upTo(Object size) {
    return 'Up to $size';
  }

  @override
  String cannotOpenFile(Object error) {
    return 'Could not open the file: $error';
  }

  @override
  String fileTooBigOne(Object size) {
    return 'One file exceeds $size: not attached.';
  }

  @override
  String filesTooBig(Object count, Object size) {
    return '$count files exceed $size: not attached.';
  }

  @override
  String attachmentNamed(Object name) {
    return 'Attachment $name';
  }

  @override
  String get removeAttachment => 'Remove attachment';

  @override
  String get download => 'Download';

  @override
  String get share => 'Share';

  @override
  String errorMessage(Object error) {
    return 'Error: $error';
  }

  @override
  String get attachmentGone => 'The attachment no longer exists.';

  @override
  String get previewNotAvailable => 'Preview not available';

  @override
  String get downloadPdf => 'Download the PDF';

  @override
  String get openPdf => 'Open the PDF';

  @override
  String get contractPermanent => 'Permanent';

  @override
  String get contractFixedTerm => 'Fixed-term';

  @override
  String get contractApprenticeship => 'Apprenticeship';

  @override
  String get other => 'Other';

  @override
  String get itemBasePay => 'Base pay';

  @override
  String get itemContingency => 'Cost-of-living allowance';

  @override
  String get itemSuperminimum => 'Above-minimum pay';

  @override
  String get itemSeniority => 'Seniority increments';

  @override
  String get itemOtherFixed => 'Other fixed item';

  @override
  String get itemBonus => 'Bonus';

  @override
  String get itemPerformanceBonus => 'Performance bonus';

  @override
  String get itemWelfare => 'Company welfare';

  @override
  String get itemFringeBenefit => 'Fringe benefits';

  @override
  String get itemCompanyCar => 'Company car';

  @override
  String get itemPensionFund => 'Pension fund (employer)';

  @override
  String get itemInsurance => 'Insurance';

  @override
  String get itemOvertime => 'Average overtime';

  @override
  String get hintBasePay =>
      'Minimum pay of the collective agreement for your level.';

  @override
  String get hintContingency => 'Cost-of-living allowance and EDR.';

  @override
  String get hintSuperminimum =>
      'Amount agreed with the company above the contract minimum.';

  @override
  String get hintSeniority => 'Raises earned with seniority.';

  @override
  String get hintOtherFixed =>
      'Other fixed items on the payslip (role allowance…).';

  @override
  String get hintBonus => 'Bonuses and one-off payments, gross.';

  @override
  String get hintPerformanceBonus =>
      'Productivity bonus, often taxed at a reduced rate.';

  @override
  String get hintMealVouchers =>
      'Value of the meal vouchers received in a year.';

  @override
  String get hintWelfare => 'Welfare credit to spend on services and refunds.';

  @override
  String get hintFringeBenefit =>
      'Goods and services paid by the company (bills, rent…).';

  @override
  String get hintCompanyCar => 'Value of the company car for mixed use.';

  @override
  String get hintPensionFund =>
      'The company\'s contribution to the pension fund.';

  @override
  String get hintInsurance => 'Health, life or accident insurance.';

  @override
  String get hintOvertime => 'How much you get on average for overtime.';

  @override
  String get hintOtherBenefit => 'Any other benefit.';

  @override
  String get perPaymentLabel => 'Per payment';

  @override
  String get perYearLabel => 'Per year';

  @override
  String get perPaymentSuffix => 'per payment';

  @override
  String get perMonthSuffix => 'a month';

  @override
  String get perYearSuffix => 'a year';

  @override
  String ccnlNamed(Object name) {
    return 'Agreement $name';
  }

  @override
  String levelNamed(Object name) {
    return 'level $name';
  }

  @override
  String get myContract => 'My contract';

  @override
  String get regionBolzano => 'Province of Bolzano';

  @override
  String get regionTrento => 'Province of Trento';

  @override
  String get regionAosta => 'Aosta Valley';

  @override
  String get regionLombardia => 'Lombardy';

  @override
  String get regionPiemonte => 'Piedmont';

  @override
  String get regionPuglia => 'Apulia';

  @override
  String get regionSardegna => 'Sardinia';

  @override
  String get regionSicilia => 'Sicily';

  @override
  String get regionToscana => 'Tuscany';

  @override
  String get netGross => 'Gross cash pay';

  @override
  String get netInps => 'INPS contributions';

  @override
  String get netIrpef => 'Income tax (IRPEF)';

  @override
  String get netRegional => 'Regional surtax';

  @override
  String get netMunicipal => 'Municipal surtax';

  @override
  String get netSubstitute => 'Tax on the performance bonus';

  @override
  String get netCuneo => 'Tax wedge cut';

  @override
  String get netIntegrativo => 'Supplementary allowance';

  @override
  String get newItem => 'New item';

  @override
  String get editItem => 'Edit item';

  @override
  String get fixedItemsRal => 'Fixed items (gross salary)';

  @override
  String get variablesAndBenefitsRat => 'Variables and benefits (total pay)';

  @override
  String get grossAmount => 'Gross amount';

  @override
  String useVouchersLast12Months(Object amount) {
    return 'Use the vouchers received in the last 12 months: $amount';
  }

  @override
  String get perPaymentHelp =>
      'The amount of one payment: it is multiplied by the number of payments (13th and 14th included).';

  @override
  String get perMonthHelp =>
      'The amount for one month: it is multiplied by 12.';

  @override
  String get perYearHelp => 'The total for one year.';

  @override
  String get descriptionOptional => 'Description (optional)';

  @override
  String get addItem => 'Add item';

  @override
  String get saveItem => 'Save item';

  @override
  String get deleteProfileQ => 'Delete this profile?';

  @override
  String deleteProfileMessage(Object title, Object date) {
    return '\"$title\", valid from $date, and its items. Transactions don\'t change.';
  }

  @override
  String get salary => 'Salary';

  @override
  String get newProfile => 'New profile';

  @override
  String get ralAndRat => 'Gross and total pay';

  @override
  String get salaryEmptyMessage =>
      'Enter your contract and the items on your payslip: you\'ll see your gross annual salary (RAL), your total pay with bonuses and benefits (RAT) and how they change over time.';

  @override
  String get createProfile => 'Create the profile';

  @override
  String get noFixedItems =>
      'No fixed items: add base pay, cost-of-living allowance, above-minimum pay…';

  @override
  String get variablesAndBenefits => 'Variables and benefits';

  @override
  String get extrasEmptyText =>
      'Bonuses, awards, meal vouchers, welfare and benefits are added to the gross salary for the total pay.';

  @override
  String monthlyPaymentsCount(Object count) {
    return '$count payments';
  }

  @override
  String partTimePercent(Object percent) {
    return 'part-time $percent%';
  }

  @override
  String hoursPerWeek(Object count) {
    return '$count hours a week';
  }

  @override
  String fromDatePrevious(Object date) {
    return 'From $date (previous)';
  }

  @override
  String validFromDate(Object date) {
    return 'Valid from $date';
  }

  @override
  String fromDateCurrent(Object date, Object current) {
    return 'From $date$current';
  }

  @override
  String get inForceSuffix => ' · current';

  @override
  String fromDate(Object date) {
    return 'From $date';
  }

  @override
  String get editProfile => 'Edit profile';

  @override
  String get deleteProfile => 'Delete profile';

  @override
  String ralRatTooltip(Object label, Object amount) {
    return '$label $amount';
  }

  @override
  String get ralShort => 'Gross';

  @override
  String get ratShort => 'Total';

  @override
  String get monthlyGross => 'Monthly gross';

  @override
  String get fullTimeRal => 'Full-time gross salary';

  @override
  String seniority(Object years, Object date) {
    return 'Seniority: $years (hired on $date)';
  }

  @override
  String get lessThanAYear => 'less than a year';

  @override
  String get yearOne => 'year';

  @override
  String get yearMany => 'years';

  @override
  String ralChangeVsPrevious(Object change) {
    return 'Gross salary $change vs the previous profile';
  }

  @override
  String get ratComposition => 'Total pay breakdown';

  @override
  String ralShareOfRat(Object percent) {
    return 'Gross salary is $percent of total pay';
  }

  @override
  String get yearlyValues => 'Yearly values';

  @override
  String totalPerYear(Object amount) {
    return 'Total $amount a year';
  }

  @override
  String get history => 'History';

  @override
  String get historySubtitle => 'Raises, level and job changes';

  @override
  String get regionNotSet => 'region not set';

  @override
  String get netShort => 'Net';

  @override
  String get surtaxes => 'Surtaxes';

  @override
  String employmentDeductionLine(Object amount) {
    return 'Employee tax credit: $amount';
  }

  @override
  String familyDeductionLine(Object amount) {
    return 'Dependants tax credits: $amount';
  }

  @override
  String cuneoDeductionLine(Object amount) {
    return 'Additional tax wedge credit: $amount';
  }

  @override
  String taxableFringeLine(Object amount) {
    return 'Fringe benefits over the threshold, taxed: $amount';
  }

  @override
  String exemptBenefitsLine(Object amount) {
    return 'Tax-free non-cash benefits: $amount';
  }

  @override
  String get estimatedNet => 'Estimated net pay';

  @override
  String taxRulesRegion(Object year, Object region) {
    return '$year tax rules · $region';
  }

  @override
  String get taxData => 'Tax details';

  @override
  String get netPerPayment => 'Net per payment';

  @override
  String get netPerYear => 'Net per year';

  @override
  String netSummary(
    Object payments,
    Object monthly,
    Object ratio,
    Object marginal,
  ) {
    return '$payments payments with the fixed items; on average $monthly a month with bonuses and awards. You keep $ratio of the gross, marginal income tax rate $marginal.';
  }

  @override
  String get netDisclaimer =>
      'Estimate over a full year of work, at steady state: the surtaxes on your payslip are those of the previous year, withheld from March to November, and the 13th month\'s pay has fewer tax credits. It doesn\'t consider other income, deductible expenses (medical costs, mortgage…) or the reduced tax on contract raises.';

  @override
  String get salariesReceived => 'Salaries received';

  @override
  String get recordSalaryAsIncome =>
      'Record your salary as income in the \"Salary\" category to compare it with the estimated net pay.';

  @override
  String get last12MonthsSalaryCategory =>
      'Last 12 months, from the Salary category';

  @override
  String get received => 'Received';

  @override
  String get averageReceivedPerMonth => 'Average received per month';

  @override
  String get estimatedNetPerPayment => 'Estimated net per payment';

  @override
  String get inLineWithEstimate => 'In line with the estimate.';

  @override
  String receivedMoreThanEstimate(Object percent) {
    return 'On average you receive $percent more than the estimate: overtime, refunds or tax credits not entered?';
  }

  @override
  String receivedLessThanEstimate(Object percent) {
    return 'On average you receive $percent less than the estimate: last year\'s surtaxes, deductions or missing items?';
  }

  @override
  String get extraMonthsExcluded =>
      'Months with a 13th or 14th payment are left out of the average.';

  @override
  String get whenHired => 'When were you hired?';

  @override
  String get validFromWhen => 'Valid from when?';

  @override
  String get between1And100 => 'Between 1 and 100';

  @override
  String get between0And1Percent => 'Between 0 and 1%';

  @override
  String get between0And15Percent => 'Between 0 and 15%';

  @override
  String get toEstimateNet => 'To estimate your net pay';

  @override
  String get regionOfResidence => 'Region of residence';

  @override
  String get forRegionalSurtax => 'For the regional surtax';

  @override
  String get regionNotSetBaseRate => 'Not set (base rate 1.23%)';

  @override
  String get usuallyBetween => 'Usually between 0 and 0.8%';

  @override
  String get exemptionUpTo => 'Exemption up to';

  @override
  String get optionalFeminine => 'Optional';

  @override
  String get employeeInps => 'Your INPS contributions';

  @override
  String inpsDefaultHelp(Object rate, Object who) {
    return 'Empty = $rate% ($who)';
  }

  @override
  String get apprentices => 'apprentices';

  @override
  String get mostContracts => 'most contracts';

  @override
  String get dependants => 'Dependants';

  @override
  String get dependentSpouse => 'Dependent spouse';

  @override
  String get childrenUnder21 => 'Children under 21';

  @override
  String get childrenUnder21Hint =>
      'No tax credit (there is the universal child allowance), but they raise the fringe benefit threshold';

  @override
  String get children21To29 => 'Children aged 21 to 29';

  @override
  String get otherDependants => 'Other relatives';

  @override
  String get parentsGrandparents => 'Parents or grandparents living with you';

  @override
  String get dependantIncomeLimit =>
      'Dependent: income up to €2,840.51 a year (€4,000 for children up to 24).';

  @override
  String get detaxedPerformanceBonus => 'Reduced-tax performance bonus';

  @override
  String get detaxedPerformanceBonusHelp =>
      '1% flat tax up to €5,000, if there is a company agreement';

  @override
  String get addFixedItemsHint =>
      'Add base pay, cost-of-living allowance, above-minimum pay…';

  @override
  String get addExtrasHint =>
      'Bonuses, awards, meal vouchers, welfare, benefits…';

  @override
  String amountPerYearSuffix(Object amount) {
    return ' · $amount a year';
  }

  @override
  String get deleteItem => 'Delete item';

  @override
  String get newContractProfile => 'New contract profile';

  @override
  String get netPerYearShort => 'Net/year';

  @override
  String get contract => 'Contract';

  @override
  String get employer => 'Employer';

  @override
  String get employerHint => 'E.g. Rossi Ltd';

  @override
  String get ccnlLabel => 'Collective agreement (CCNL)';

  @override
  String get ccnlHint => 'E.g. Retail, Metalworkers';

  @override
  String get level => 'Level';

  @override
  String get levelHint => 'E.g. 3rd, C2, Manager';

  @override
  String get contractType => 'Contract type';

  @override
  String get monthlyPayments => 'Payments per year';

  @override
  String get monthlyPaymentsHelp =>
      '13 with the 13th-month pay, 14 with the 14th as well.';

  @override
  String get workingTimePercent => 'Working time (%)';

  @override
  String get fullTimeHelp => '100 = full time';

  @override
  String get hoursPerWeekLabel => 'Hours per week';

  @override
  String get optionalMasculine => 'Optional';

  @override
  String get validFromLabel => 'Valid from';

  @override
  String get hireDate => 'Hire date';

  @override
  String get notes => 'Notes';

  @override
  String get notesHint => 'E.g. Promotion to level 2';

  @override
  String get payItems => 'Pay items';

  @override
  String get grossAsOnPayslip => 'Gross amounts, as on the payslip';

  @override
  String get removeDate => 'Remove the date';

  @override
  String get remove => 'Remove';

  @override
  String get suggestedQ1 => 'What did I spend the most on this month?';

  @override
  String get suggestedQ2 =>
      'Which month of the last year did I spend the most, and why?';

  @override
  String get suggestedQ3 =>
      'Compare this month\'s spending with the average of the last 6 months';

  @override
  String get suggestedQ4 => 'How am I doing with my budgets this month?';

  @override
  String get suggestedQ5 =>
      'What subscriptions and recurring expenses do I have?';

  @override
  String suggestedQ6(Object amount) {
    return 'Where can I save $amount a month?';
  }

  @override
  String suggestedQ7(Object amount) {
    return 'Can I afford a $amount purchase?';
  }

  @override
  String get suggestedQ8 => 'Am I doing well with my savings goals?';

  @override
  String get newConversation => 'New conversation';

  @override
  String get openAiNotConnected => 'OpenAI is not connected';

  @override
  String get connectFromSettings =>
      'Connect it from the settings to use the assistant.';

  @override
  String get askMeAboutFinances => 'Ask me something about your finances';

  @override
  String get assistantIntro =>
      'I read your transactions, accounts, goals and debts to answer and give you advice. I\'m not a financial advisor: always double-check important decisions.';

  @override
  String movementUndone(Object kind) {
    return '$kind undone';
  }

  @override
  String movementAdded(Object kind) {
    return '$kind added';
  }

  @override
  String get viewTransactions => 'View transactions';

  @override
  String get thinking => 'Thinking…';

  @override
  String get askAQuestion => 'Ask a question…';

  @override
  String get send => 'Send';

  @override
  String get openAiModel => 'OpenAI model';

  @override
  String get orTypeModelName => 'Or type the model name';

  @override
  String get disconnectAssistantQ => 'Disconnect the assistant?';

  @override
  String get disconnectChatGptMessage =>
      'Sign out of the ChatGPT account on this device: access is revoked and the current conversation closed.';

  @override
  String get disconnectApiKeyMessage =>
      'The API key is deleted from this device and the current conversation closed. The key remains valid on OpenAI: if you don\'t need it anymore, revoke it from the dashboard.';

  @override
  String get disconnect => 'Disconnect';

  @override
  String get chatGptAccount => 'ChatGPT account';

  @override
  String connectedWithChatGpt(Object who, Object plan) {
    return 'Connected with ChatGPT: $who$plan';
  }

  @override
  String get connectedWithApiKey => 'Connected with an OpenAI API key';

  @override
  String get assistantOptional =>
      'Optional: ask questions about your transactions with ChatGPT';

  @override
  String get aiAssistant => 'AI assistant';

  @override
  String get connectChatGpt => 'Connect ChatGPT';

  @override
  String get connectOpenAi => 'Connect OpenAI';

  @override
  String get connectChatGptSubtitle =>
      'With your Go or Plus subscription, or an API key';

  @override
  String get connectOpenAiSubtitle =>
      'With an API key. Data is sent only when you ask a question';

  @override
  String get openAssistantSubtitle =>
      'Ask where you spend the most, for advice, whether you can afford a purchase. By voice: hold + and swipe up.';

  @override
  String get model => 'Model';

  @override
  String get chosenAutomatically => 'Chosen automatically';

  @override
  String get signOutChatGpt => 'Sign out of ChatGPT';

  @override
  String get disconnectOpenAi => 'Disconnect OpenAI';

  @override
  String get revokeAccessSubtitle =>
      'Revoke access and delete the tokens from this device';

  @override
  String get deleteKeySubtitle => 'Delete the key from this device';

  @override
  String get chatGptModel => 'ChatGPT model';

  @override
  String get openAiNoModels => 'OpenAI didn\'t return a list of models.';

  @override
  String connectionFailed(Object error) {
    return 'Connection failed: $error';
  }

  @override
  String get checkingKey => 'Checking the key…';

  @override
  String get connectWithKey => 'Connect with the key';

  @override
  String get connectTheAssistant => 'Connect the assistant';

  @override
  String get connectChatGptIntro =>
      'Sign in with your ChatGPT account: questions use your subscription (Go, Plus, Pro or Business), at no extra cost.';

  @override
  String get connectWebIntro =>
      'On the web you use an OpenAI API key; \"Continue with ChatGPT\" is available in the phone app.';

  @override
  String get acceptDataSentToOpenAi =>
      'I agree that my financial data is sent to OpenAI';

  @override
  String get signingIn => 'Signing in…';

  @override
  String get continueWithChatGpt => 'Continue with ChatGPT';

  @override
  String get openAiSignInHint =>
      'The OpenAI sign-in page opens. You can set a weekly limit for Financee in ChatGPT, Settings > Usage.';

  @override
  String get hideApiKey => 'Hide the API key';

  @override
  String get orUseApiKey => 'Or use an API key (pay as you go)';

  @override
  String get copyKeyUrl => 'Copy the address to create the key';

  @override
  String copiedUrl(Object url) {
    return 'Copied: $url';
  }

  @override
  String get apiKey => 'API key';

  @override
  String get apiCostsHelp => 'Costs go to your OpenAI API account';

  @override
  String get show => 'Show';

  @override
  String get hide => 'Hide';

  @override
  String get assistantPrivacyPoints =>
      '• When you ask a question, your transactions (dates, amounts, categories, descriptions), accounts, goals and debts are sent to OpenAI to answer.\n• The key and sign-in stay in this device\'s keychain and don\'t end up in backups.\n• Conversations aren\'t saved in the app and we ask OpenAI not to keep them.\n• You can disconnect the assistant any time from the settings.';

  @override
  String get voiceNothingHeard =>
      'I didn\'t hear anything. Tap the microphone and try again.';

  @override
  String get voiceNeedsMic =>
      'Microphone permission is needed: turn it on in your phone\'s settings.';

  @override
  String get voiceUnreachable =>
      'Speech recognition can\'t be reached. Check your connection.';

  @override
  String get voiceMicBusy => 'The microphone is busy. Try again in a moment.';

  @override
  String get voiceLanguageUnavailable =>
      'English isn\'t available for dictation on this device.';

  @override
  String get voiceNotUnderstood =>
      'I couldn\'t understand. Try again or type the question.';

  @override
  String get voiceExample =>
      '\"How much did I spend at restaurants this month?\"';

  @override
  String get voiceNotAvailable =>
      'Speech recognition is not available: type the question.';

  @override
  String get openFullChat => 'Open the full chat';

  @override
  String get typeTheQuestion => 'Type the question';

  @override
  String get typeYourQuestion => 'Type your question';

  @override
  String get listening => 'I\'m listening…';

  @override
  String get tapMicAndAsk => 'Tap the microphone and ask a question';

  @override
  String forExample(Object example) {
    return 'For example: $example';
  }

  @override
  String get imDone => 'I\'m done';

  @override
  String get speak => 'Speak';

  @override
  String get cannotReachOpenAi =>
      'Can\'t reach OpenAI. Check your connection and try again.';

  @override
  String get openAiResponseInterrupted => 'OpenAI\'s response was cut off.';

  @override
  String get chatGptUsageLimit =>
      'You\'ve reached your ChatGPT plan usage limit for Financee. You can check it in ChatGPT, Settings > Usage.';

  @override
  String get chatGptPlanUnavailable =>
      'The ChatGPT plan is not available right now. Try again shortly.';

  @override
  String get chatGptNotEligible =>
      'Your ChatGPT account can\'t use the plan in external apps (Go, Plus, Pro or Business is needed).';

  @override
  String chatGptUnsupported(Object param) {
    return 'Request not supported by the ChatGPT plan$param: try another model.';
  }

  @override
  String get chatGptSessionInvalid =>
      'The ChatGPT session is no longer valid: sign in again.';

  @override
  String get responseInterruptedRetry =>
      'The response was cut off before the end. Try again.';

  @override
  String get chatGptPlanForbidden =>
      'The ChatGPT plan can\'t be used for this request.';

  @override
  String get modelNotFoundChoose =>
      'Model not found: choose another one in the settings.';

  @override
  String get usageLimitReached => 'Usage limit reached. Try again later.';

  @override
  String get openAiNotResponding =>
      'OpenAI isn\'t responding right now. Try again shortly.';

  @override
  String openAiErrorCode(Object code) {
    return 'OpenAI error$code.';
  }

  @override
  String get openAiEmptyResponse => 'Empty response from OpenAI.';

  @override
  String get invalidApiKey => 'Invalid or revoked API key.';

  @override
  String get keyNoAccess =>
      'The key doesn\'t have access to this resource or the chosen model.';

  @override
  String get modelNotFoundCheck =>
      'Model not found: check the name in the settings.';

  @override
  String get openAiLimitOrCredit =>
      'Limit reached or credit exhausted on the OpenAI account. Try again later or check billing.';

  @override
  String openAiErrorStatus(Object status) {
    return 'OpenAI error ($status).';
  }

  @override
  String get invalidSignInState =>
      'Invalid sign-in response (different state). Try again.';

  @override
  String get signInCancelled => 'Sign-in cancelled.';

  @override
  String signInFailedWith(Object error) {
    return 'Sign-in failed: $error';
  }

  @override
  String get signInMissingCode => 'Sign-in failed: missing code.';

  @override
  String get signInNoClientId =>
      'Sign-in failed: OpenAI didn\'t issue a client ID.';

  @override
  String get invalidSignInClient =>
      'Invalid sign-in response (different client). Try again.';

  @override
  String get planNotAuthorized =>
      'You didn\'t authorize the use of the ChatGPT plan for Financee. Try again and accept all permissions.';

  @override
  String chatGptSignInFailed(Object code) {
    return 'ChatGPT sign-in failed ($code). Try again.';
  }

  @override
  String get invalidIdToken => 'Invalid ID token.';

  @override
  String get invalidIdTokenClaims =>
      'Invalid ID token (issuer, audience, expiry or nonce).';

  @override
  String get chatGptSessionExpired =>
      'The ChatGPT session has expired: sign in again.';

  @override
  String get openAiNoToken => 'OpenAI didn\'t return a token.';

  @override
  String get cannotReadReceipt => 'I couldn\'t read the receipt.';

  @override
  String get aiLanguageName => 'inglese';

  @override
  String get connectAssistantFirst =>
      'Connect the AI assistant in the settings first.';

  @override
  String get noReadableReceipt =>
      'I didn\'t find a readable receipt in the photo. Try again with a sharper, straighter photo.';

  @override
  String get assistantNotConnected => 'AI assistant not connected.';

  @override
  String get signInCompleted => 'Sign-in completed.';

  @override
  String get backToFinancee => 'Back to Financee';

  @override
  String get signInTimedOut => 'Sign-in timed out. Try again.';

  @override
  String get signInNotCompleted => 'Sign-in not completed. Try again.';

  @override
  String get notConnectedChatGpt => 'You\'re not connected with ChatGPT.';

  @override
  String get noModelForPlan => 'No model available with your ChatGPT plan.';

  @override
  String get preparingTransactions => 'Preparing the transactions…';

  @override
  String get savingBudget => 'Saving the budget…';

  @override
  String get recordingTransaction => 'Recording the transaction…';

  @override
  String get readingYourTransactions => 'Reading your transactions…';

  @override
  String get analyzingData => 'Analyzing your data…';

  @override
  String get openAiNoAnswer => 'OpenAI didn\'t give an answer.';

  @override
  String get assistantCouldNotAnswer => 'The assistant couldn\'t answer.';

  @override
  String get writing => 'Writing…';

  @override
  String get aiNumberStyle => 'all\'inglese';

  @override
  String get fromSiri => 'from Siri';

  @override
  String get fromGoogleAssistant => 'from Google Assistant';

  @override
  String get fromLink => 'from a link';

  @override
  String oneExpenseAdded(Object from) {
    return '1 expense added$from';
  }

  @override
  String expensesAdded(Object count, Object from) {
    return '$count expenses added$from';
  }

  @override
  String get oneExpenseToComplete => '1 expense to complete';

  @override
  String expensesToComplete(Object count) {
    return '$count expenses to complete';
  }

  @override
  String get checkAmountCategoryAccount =>
      'Check that the amount, category and account are right.';

  @override
  String get deletedFeminine => 'Deleted';

  @override
  String get fix => 'Fix';

  @override
  String get amountMissing => 'Amount missing';

  @override
  String get complete => 'Complete';

  @override
  String get allExpenses => 'All expenses';

  @override
  String get allIncome => 'All income';

  @override
  String get allTransactions => 'All transactions';

  @override
  String get wholePeriod => 'All time';

  @override
  String untilDate(Object date) {
    return 'Until $date';
  }

  @override
  String get widgetTotalBalance => 'Total balance';

  @override
  String get widgetBudgets => 'Budgets';

  @override
  String get widgetUpcoming => 'Upcoming expenses';

  @override
  String get widgetAddExpense => 'Add expense';

  @override
  String get onboardingWelcomeMessage =>
      'Keep track of expenses, income and savings in one place, calmly and without spreadsheets.';

  @override
  String get onboardingFeatureTrack =>
      'Log an expense in seconds, even by voice';

  @override
  String get onboardingFeatureBudgets =>
      'Set budgets and see upcoming payments ahead of time';

  @override
  String get onboardingFeatureReports =>
      'See where your money goes with reports and forecasts';

  @override
  String get onboardingDataTitle => 'How your data is organised';

  @override
  String get onboardingDataMessage =>
      'A few ideas, the same throughout the app.';

  @override
  String get onboardingDataAccounts =>
      'Where your money is: current account, cash, cards, meal vouchers.';

  @override
  String get onboardingDataMovements =>
      'Expenses, income and transfers between accounts, each with a date and a category.';

  @override
  String get onboardingDataCategoriesTitle => 'Categories and budgets';

  @override
  String get onboardingDataCategories =>
      'They group your transactions; each expense category can have a monthly limit.';

  @override
  String get onboardingDataPlanningTitle => 'Recurring, debts and goals';

  @override
  String get onboardingDataPlanning =>
      'Payments that repeat, loans to pay back and savings to put aside.';

  @override
  String get onboardingPrivacyTitle => 'Your data stays yours';

  @override
  String get onboardingPrivacyMessage =>
      'Financee works without an account and without a connection.';

  @override
  String get onboardingPrivacyDevice =>
      'Everything is saved only on this device';

  @override
  String get onboardingPrivacyBackup =>
      'Backups are a file you keep wherever you like, automatically too';

  @override
  String get onboardingPrivacyAssistant =>
      'The AI assistant is optional: connect it yourself if you need it';

  @override
  String get onboardingSetupTitle => 'Let\'s get set up';

  @override
  String get onboardingSetupMessage =>
      'Just a couple of choices. You can change everything later in the settings.';

  @override
  String get onboardingFirstAccount => 'Your first account';

  @override
  String get onboardingFirstAccountSubtitle =>
      'Add more accounts, such as cash or cards, whenever you like.';

  @override
  String get onboardingAccountName => 'Account name';

  @override
  String get onboardingHaveBackup => 'Already have a backup? Restore it';

  @override
  String get onboardingRestored =>
      'Data restored from the backup: your accounts and transactions are ready.';

  @override
  String get onboardingStart => 'Get started';

  @override
  String tourStepCounter(Object current, Object total) {
    return '$current of $total';
  }

  @override
  String get tourNext => 'Next';

  @override
  String get tourBack => 'Back';

  @override
  String get tourOverviewTitle => 'Your overview';

  @override
  String get tourOverviewMessage =>
      'The balance of all your accounts with this month\'s income and expenses. Change month with the arrows at the top; further down you\'ll find budgets, upcoming payments and charts.';

  @override
  String get tourAddTitle => 'Add a transaction';

  @override
  String get tourAddMessage =>
      'Tap here to record an expense, some income or a transfer between accounts. An amount and a category are enough.';

  @override
  String get tourAccountsTitle => 'Your accounts';

  @override
  String get tourAccountsMessage =>
      'Every transaction belongs to an account. Tap an account to see its transactions; add more from the Accounts tab.';

  @override
  String get tourSectionsTitle => 'The sections';

  @override
  String get tourSectionsMessage =>
      'Activity, Accounts, Reports and Recurring. Press and hold a tab, then drag it to change the order.';

  @override
  String get tourBudgetsTitle => 'Budgets and settings';

  @override
  String get tourBudgetsMessage =>
      'Here you set budgets for each category and manage categories, currency, language and backups. A number on the button flags budgets over the threshold.';

  @override
  String get tourAssistantTitle => 'AI assistant';

  @override
  String get tourAssistantMessage =>
      'Optional: connect it in the settings to dictate expenses, read receipts and ask questions about your money.';

  @override
  String get tourAssistantMessagePhone =>
      'Optional: connect it in the settings to dictate expenses, read receipts and ask questions about your money. Then press and hold + and slide up.';

  @override
  String get guide => 'Guide';

  @override
  String get guideSubtitle => 'The tour and tips for getting to know the app';

  @override
  String get replayTour => 'Replay the tour';

  @override
  String get replayTourSubtitle => 'The main features, highlighted on Home';

  @override
  String get showHintsAgain => 'Show tips again';

  @override
  String get showHintsAgainSubtitle =>
      'They come back the first time you reopen each section';

  @override
  String get hintsWillShowAgain =>
      'Tips will show again when you open each section';

  @override
  String get hintMovementsTitle => 'All your transactions';

  @override
  String get hintMovementsMessage =>
      'Search by description and filter by account, type or tag. Tap a transaction to edit it, swipe it sideways to delete it.';

  @override
  String get hintAccountsTitle => 'Accounts, goals and debts';

  @override
  String get hintAccountsMessage =>
      'Here you see each account\'s balance and can add new ones. Further down, keep track of savings goals and debts to pay back.';

  @override
  String get hintReportsTitle => 'Where your money goes';

  @override
  String get hintReportsMessage =>
      'Choose a month, a year or a range to see expenses and income by category and tag, the trend and your savings rate. You can also export to CSV from here.';

  @override
  String get hintRecurringTitle => 'Recurring payments';

  @override
  String get hintRecurringMessage =>
      'Rent, bills, subscriptions: add them once and the app reminds you when they\'re due, in the list or on the calendar. They can also be recorded automatically.';

  @override
  String get hintBudgetsTitle => 'Budgets and categories';

  @override
  String get hintBudgetsMessage =>
      'Use “Add” to give an expense category a monthly budget: you\'ll get a warning as you approach the limit. You can also create and edit categories here.';

  @override
  String get hintSalaryTitle => 'Your salary';

  @override
  String get hintSalaryMessage =>
      'Enter your contract details to keep track of your gross and total pay and get an estimate of your net pay.';

  @override
  String get hintForecastTitle => 'Balance forecast';

  @override
  String get hintForecastMessage =>
      'Using today\'s balance, your recurring payments and your average variable spending, it estimates how your balance will develop over the coming months and whether it may drop below zero.';

  @override
  String get hintTagsTitle => 'Tags';

  @override
  String get hintTagsMessage =>
      'Tags group transactions from different categories, such as a holiday or a project. Add them from the transaction form and find them in filters and reports.';

  @override
  String budgetFixedDue(Object due, Object free) {
    return '$due of fixed expenses still to pay · $free free';
  }

  @override
  String budgetFixedDueOver(Object due, Object over) {
    return '$due of fixed expenses still to pay: you will go over by $over';
  }

  @override
  String get budgetFixedDueHidden => 'Fixed expenses still to pay';

  @override
  String linkedRecurringPayment(Object name, Object date) {
    return 'Payment of “$name” due $date';
  }

  @override
  String get linkedRecurringHint =>
      'Linked automatically: the due date will show as paid.';

  @override
  String linkedRecurringExisting(Object name) {
    return 'Linked to the recurring expense “$name”';
  }

  @override
  String get unlink => 'Unlink';

  @override
  String changeFromUsual(Object change, Object usual) {
    return '$change compared to usual ($usual)';
  }

  @override
  String get higherThanUsual => 'Higher than usual';

  @override
  String get lowerThanUsual => 'Lower than usual';

  @override
  String get unusualAmounts => 'Unusual amounts';

  @override
  String get unusualAmountsSubtitle => 'Recent payments that differ from usual';

  @override
  String amountInsteadOf(Object amount, Object usual) {
    return '$amount instead of $usual';
  }

  @override
  String get thisMonthCapital => 'This month';

  @override
  String get expectedIncome => 'Expected income';

  @override
  String get incomeAverageNote => '3-month average';

  @override
  String get incomeReceivedNote => 'already received';

  @override
  String get fixedExpensesLabel => 'Fixed expenses';

  @override
  String fixedStillDue(Object amount) {
    return '$amount still to pay';
  }

  @override
  String get fixedAllPaid => 'all paid';

  @override
  String get spendableLabel => 'Spendable';

  @override
  String get otherExpensesSoFar => 'Other spending so far';

  @override
  String get leftToSpend => 'Left to spend';

  @override
  String get syncDevices => 'Sync devices';

  @override
  String get syncDevicesSubtitle =>
      'Copy your data from one device to another with a QR code, on the same Wi-Fi network and without a server';

  @override
  String get syncShowQr => 'Show the QR code';

  @override
  String get syncShowQrSubtitle => 'This device has the right data';

  @override
  String get syncScanQr => 'Scan the QR code';

  @override
  String get syncScanQrSubtitle => 'Align this device with the other one';

  @override
  String get syncPreparing => 'Preparing the data…';

  @override
  String get syncShowHow =>
      'On the other device open Settings > Sync devices > Scan the QR code.';

  @override
  String get syncShowNotes =>
      'Keep this screen open: both devices must be on the same Wi-Fi network. The code works once, for 5 minutes: don\'t show it to anyone else.';

  @override
  String get syncSent => 'Data sent';

  @override
  String get syncSentMessage =>
      'Finish syncing on the other device. The data on this device hasn\'t changed.';

  @override
  String get syncCodeExpired => 'Code expired';

  @override
  String get syncCodeExpiredMessage =>
      'For security, the code works for 5 minutes.';

  @override
  String get syncNewCode => 'New code';

  @override
  String get syncFailedTitle => 'Sync failed';

  @override
  String get syncRetry => 'Try again';

  @override
  String get syncScanHint =>
      'Point the camera at the code shown on the other device';

  @override
  String get syncNotACode => 'This isn\'t a Financee sync code.';

  @override
  String get syncCameraDenied =>
      'To read the code, allow Financee to use the camera in the device settings.';

  @override
  String get syncCameraUnavailable => 'The camera isn\'t available.';

  @override
  String get syncReceiving => 'Receiving the data from the other device…';

  @override
  String get syncReceivingHint =>
      'If asked, allow access to devices on your local network.';

  @override
  String get syncReceivedData => 'Data from the other device';

  @override
  String get syncReplaceWarning =>
      'The data on this device will be replaced: anything entered only here will be gone. A copy is saved first.';

  @override
  String get syncAlign => 'Align this device';

  @override
  String get syncReplaceMessage =>
      'Accounts, transactions and everything else on this device will match the other one. A copy of the current data is saved first.';

  @override
  String get syncDone => 'Devices aligned';

  @override
  String get syncDoneMessage =>
      'This device now has the same data as the other one.';

  @override
  String syncSafetyCopy(Object folder, Object file) {
    return 'The previous data is in $folder, in the file $file.';
  }

  @override
  String get syncNoNetwork =>
      'Connect the device to a Wi-Fi network and try again.';

  @override
  String get syncUnreachable =>
      'The other device isn\'t responding. Check that both are on the same Wi-Fi network, that the code is still on screen and that Financee can access the local network.';

  @override
  String get syncExpired =>
      'The code is no longer valid: show a new one on the other device.';

  @override
  String get syncDamaged =>
      'The received data can\'t be read. Try again with a new code.';
}
