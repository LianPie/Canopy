$("#tasksMenu").addClass("active");

function updateRecurrenceVisibility() {
    var type = $('#taskRecurrenceType').val();
    $('#taskRecurrenceWeeklyRow').toggleClass('d-none', type !== 'Weekly');
    $('#taskRecurrenceMonthlyRow').toggleClass('d-none', type !== 'Monthly');

    var hasDeadline = !!$('#taskDeadline').val();
    var isRecurring = type !== 'none';
    $('#taskRecurrenceEndedRow').toggleClass('d-none', !(isRecurring && hasDeadline));
}

$('#taskRecurrenceType').on('change', updateRecurrenceVisibility);
$('#taskDeadline').on('change', updateRecurrenceVisibility);
$(document).ready(updateRecurrenceVisibility);
const QUICK_PICK_WEEKDAY_LABELS = window.taskPageConfig.weekdays;

const WEEKDAY_ORDER = [
    'Saturday',
    'Sunday',
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday'
];

function getWeekdayNameJs(date) {
    const names = [
        'Sunday',
        'Monday',
        'Tuesday',
        'Wednesday',
        'Thursday',
        'Friday',
        'Saturday'
    ];

    return names[date.getDay()];
}

function buildTaskDeadlineQuickPicks() {
    const $wrap = $('#taskDeadlineQuickPicks');
    $wrap.empty();

    const today = new Date();
    today.setHours(0, 0, 0, 0);

    const chips = [];

    chips.push({
        label: window.taskPageConfig.today,
        date: new Date(today)
    });

    const tomorrow = new Date(today.getTime() + 86400000);

    chips.push({
        label: window.taskPageConfig.tomorrow,
        date: tomorrow
    });

    const todayWeekdayName = getWeekdayNameJs(today);
    const todayIndex = WEEKDAY_ORDER.indexOf(todayWeekdayName);

    for (let i = 2; i < 7; i++) {
        const d = new Date(today.getTime() + i * 86400000);
        const weekdayIndex = (todayIndex + i) % 7;

        chips.push({
            label: QUICK_PICK_WEEKDAY_LABELS[WEEKDAY_ORDER[weekdayIndex]],
            date: d
        });
    }

    chips.forEach(chip => {
        const $badge = $(`<span class="badge badge-light-primary rounded-pill px-3 py-2" style="cursor:pointer">${chip.label}</span>`);
        $badge.on('click', () => setTaskDeadlineQuick(chip.date, $badge));
        $wrap.append($badge);
    });
}

function setTaskDeadlineQuick(date, $clickedBadge) {

    const iso = toLocalISODate(date);

    var isPersian = $('html').attr('lang') === 'fa' || $('html').attr('lang') === 'fa-IR';
    var $input = $('#taskDeadline');

    if (isPersian) {
        var pd = new persianDate(date);
        var persianSlash = pd.format('YYYY/MM/DD');

        $input.val(persianSlash);

        var $hidden = $input.next('input[type="hidden"]');
        if ($hidden.length) {
            $hidden.val(iso).trigger('change');
        }
    } else {
        $input.val(iso);
    }

    $('#taskDeadlineQuickPicks .badge').removeClass('badge-primary').addClass('badge-light-primary');
    $clickedBadge.removeClass('badge-light-primary').addClass('badge-primary');

    if (typeof updateRecurrenceVisibility === 'function') {
        updateRecurrenceVisibility();
    }
}

$(document).ready(function () {
    initPersianDatepickers($('.persian-date-input').closest('form'));
    buildTaskDeadlineQuickPicks();
});

$(document).ready(function () {
    var taskId = $('#taskId').val();

    //if editing
    if (taskId) {
        $.get('/api/tasks/' + taskId, function (task) {
            $('#taskTitle').val(task.title);
            $('#taskDesc').val(task.description);
            if (task.deadLine) {
                $('#taskDeadline').val(task.deadLine.split('T')[0]);
            }
            $('#taskStatus').prop('checked', task.status);
        }).fail(function () {
            toastr.error('@_localizer["NotfoundMs"]');
            window.location.href = '/Dashboard/Tasks';
        });
    }

    // submit
    $('#taskForm').submit(function (e) {
        e.preventDefault();
        var deadlineRaw = $('#taskDeadline').val();
        var recurrenceType = $('#taskRecurrenceType').val();

        var data = {
            title: $('#taskTitle').val(),
            description: $('#taskDesc').val(),
            deadLine: normalizeToGregorian(deadlineRaw),
            status: taskId ? $('#taskStatus').is(':checked') : false,
            recurrence: recurrenceType,
            recurrenceWeekday: recurrenceType === 'Weekly' ? $('#taskRecurrenceWeekday').val() : null,
            recurrenceMonthDay: recurrenceType === 'Monthly' ? parseInt($('#taskRecurrenceMonthDay').val(), 10) : null,
            isRecurrenceEnded: $('#taskRecurrenceEnded').is(':checked')
        };
        console.log(data);

        var url = taskId ? '/api/tasks/' + taskId : '/api/tasks';
        var method = taskId ? 'PUT' : 'POST';

        $.ajax({
            url: url,
            type: method,
            contentType: 'application/json',
            data: JSON.stringify(data),
            success: function () {
                toastr.success("@_localizer['SavedMs']!");
                window.location.href = '/Dashboard/Tasks';
            },
            error: function (xhr) {
                toastr.error('@_localizer["errorMs"]');
                console.log('STATUS:', xhr.status);
                console.log('RESPONSE:', xhr.responseText);
                toastr.error('@_localizer["errorMs"]');
            }
        });
    });
});