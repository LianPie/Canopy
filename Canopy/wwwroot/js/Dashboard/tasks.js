$(document).ready(function () {
    const initialTaskId = $('#taskId').val();

    if (initialTaskId) {
        $.get('/api/tasks/' + initialTaskId, function (task) {
            $('#taskTitle').val(task.title ?? '');
            $('#taskDesc').val(task.description ?? '');
            $('#taskStatus').prop('checked', task.status);

            $('#taskRecurrenceType')
                .val(task.recurrence ?? 'None')
                .trigger('change');

            $('#taskRecurrenceWeekday').val(task.recurrenceWeekday ?? 'Saturday');
            $('#taskRecurrenceMonthDay').val(task.recurrenceMonthDay ?? 1);
            $('#taskRecurrenceEnded').prop('checked', task.isRecurrenceEnded);

            updateRecurrenceVisibility();
        }).fail(function (xhr) {
            console.error('Could not load task:', xhr.status, xhr.responseText);
            toastr.error(window.taskPageConfig.notFound);
        });
    }

    $('#taskForm').off('submit').on('submit', function (e) {
        e.preventDefault();

        // Read the ID NOW, not when the page initially loads.
        const taskId = $('#taskId').val();

        const $deadline = $('#taskDeadline');
        const $hiddenDeadline = $deadline.next('input[type="hidden"]');

        // Persian datepickers keep the Gregorian date in the hidden input.
        const deadlineRaw = $hiddenDeadline.length && $hiddenDeadline.val()
            ? $hiddenDeadline.val()
            : normalizeToGregorian($deadline.val());

        const recurrenceType = $('#taskRecurrenceType').val();

        const data = {
            title: $('#taskTitle').val(),
            description: $('#taskDesc').val(),
            deadLine: deadlineRaw || null,
            status: taskId ? $('#taskStatus').is(':checked') : false,
            recurrence: recurrenceType,
            recurrenceWeekday: recurrenceType === 'Weekly'
                ? $('#taskRecurrenceWeekday').val()
                : null,
            recurrenceMonthDay: recurrenceType === 'Monthly'
                ? parseInt($('#taskRecurrenceMonthDay').val(), 10)
                : null,
            isRecurrenceEnded: $('#taskRecurrenceEnded').is(':checked')
        };

        const url = taskId
            ? '/api/tasks/' + taskId
            : '/api/tasks';

        const method = taskId ? 'PUT' : 'POST';

        console.log('Task ID:', taskId);
        console.log('Request:', method, url);
        console.log('Data:', data);

        $.ajax({
            url: url,
            type: method,
            contentType: 'application/json',
            data: JSON.stringify(data),

            success: function () {
                toastr.success(window.taskPageConfig.saved);

                if (window.taskPageConfig.redirectOnSave) {
                    window.location.href = '/Dashboard/Tasks';
                } else {
                    $(document).trigger('task:saved');
                }
            },

            error: function (xhr) {
                console.error('STATUS:', xhr.status);
                console.error('RESPONSE:', xhr.responseText);
                toastr.error(window.taskPageConfig.error);
            }
        });
    });
});