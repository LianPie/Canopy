using Canopy.Models;
using Canopy.Repositories;
using Canopy.Services;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using System.Security.Claims;
using System.Text.Json;
using System.Threading.Tasks;

namespace Canopy.Controllers
{
    [Authorize]
    [Route("api/tasks")]
    [ApiController]
    public class TasksController : ControllerBase
    {

        private readonly ITasksRepository _taskRepo;
        private readonly INotificationService _notificationService;

        public TasksController(ITasksRepository taskRepo, INotificationService notificationService)
        {
            _taskRepo = taskRepo;
            _notificationService = notificationService;
        }
        private int GetUserId()
        {
            var claim = User.FindFirst(ClaimTypes.NameIdentifier);
            return int.Parse(claim?.Value ?? throw new UnauthorizedAccessException("User not authenticated"));
        }

        [HttpGet]
        public IActionResult GetAll()
        {
            var tasks = _taskRepo.GetAllByUser(GetUserId());
            return Ok(tasks);
        }

        [HttpGet("by-date")]
        public IActionResult GetByDate([FromQuery] string date)
        {
            if (!DateTime.TryParse(date, System.Globalization.CultureInfo.InvariantCulture, System.Globalization.DateTimeStyles.None, out var parsed))
                return BadRequest("Invalid date");
            var tasks = _taskRepo.GetByDate(GetUserId(), parsed);
            return Ok(tasks);
        }

        [HttpGet("no-date")]
        public IActionResult GetWithoutDate()
        {
            var tasks = _taskRepo.GetWithoutDate(GetUserId());
            return Ok(tasks);
        }

        [HttpGet("Getreaccuring")]
        public IActionResult Getreaccuring()
        {
            var tasks = _taskRepo.Getreaccuring(GetUserId());
            return Ok(tasks);
        }

        [HttpGet("{id}")]
        public IActionResult GetById(int id)
        {
            var task = _taskRepo.GetByIdForUser(id, GetUserId());

            if (task == null)
                return NotFound();

            return Ok(task);
        }

        [HttpPost]
        public async Task<IActionResult> Create([FromBody] TaskDataViewModel viewModel)
        {
            try
            {
                var creatorId = GetUserId();
                var assigneeId = viewModel.AssigneeId ?? creatorId;

                var task = new PlannedTask
                {
                    Title = viewModel.Title,
                    Description = viewModel.Description,
                    DeadLine = viewModel.DeadLine,
                    Status = viewModel.Status,
                    ProjectId = viewModel.ProjectId,
                    GroupId = viewModel.GroupId,
                    CreatorId = creatorId,
                    AssignedToUID = assigneeId,
                    DateCreated = DateTime.UtcNow,

                    Recurrence = viewModel.Recurrence,
                    RecurrenceWeekday = viewModel.Recurrence == RecurrenceType.Weekly ? viewModel.RecurrenceWeekday : null,
                    RecurrenceMonthDay = viewModel.Recurrence == RecurrenceType.Monthly ? viewModel.RecurrenceMonthDay : null,
                    IsRecurrenceEnded = viewModel.IsRecurrenceEnded
                };

                var created = _taskRepo.Create(task);

                if (assigneeId != creatorId)
                {
                    await _notificationService.SendAsync(
                        assigneeId,
                        NotificationType.TaskAssigned,
                        JsonSerializer.Serialize(new { taskId = created.Id, taskTitle = created.Title, assignedBy = User.Identity!.Name })
                    );
                }

                return Ok(created);
            }
            catch (Exception)
            {
                return StatusCode(500, "Failed to create task");
            }
        }

        [HttpPut("{id}")]
        public async Task<IActionResult> Update(int id, [FromBody] TaskDataViewModel viewModel)
        {
            try
             {
                var target = _taskRepo.GetByIdForUser(id, GetUserId());
                if (target == null)
                {
                    return NotFound("Task not found or access denied");
                }

                var previousAssigneeId = target.AssignedToUID;
                var newAssigneeId = viewModel.AssigneeId ?? GetUserId();

                target.Title = viewModel.Title;
                target.Description = viewModel.Description;
                target.DeadLine = viewModel.DeadLine;
                target.Status = viewModel.Status;
                target.AssignedToUID = newAssigneeId;

                target.Recurrence = viewModel.Recurrence;
                target.RecurrenceWeekday = viewModel.Recurrence == RecurrenceType.Weekly ? viewModel.RecurrenceWeekday : null;
                target.RecurrenceMonthDay = viewModel.Recurrence == RecurrenceType.Monthly ? viewModel.RecurrenceMonthDay : null;
                target.IsRecurrenceEnded = viewModel.IsRecurrenceEnded;

                _taskRepo.Update(target);

                if (newAssigneeId != previousAssigneeId && newAssigneeId != GetUserId())
                {
                    await _notificationService.SendAsync(
                        newAssigneeId,
                        NotificationType.TaskAssigned,
                        JsonSerializer.Serialize(new { taskId = target.Id, taskTitle = target.Title, assignedBy = User.Identity!.Name })
                    );
                }

                return Ok(target);
            }
            catch (Exception)
            {
                return StatusCode(500, "Failed to Update task");
            }
        }

        [HttpDelete("{id}")]
        public IActionResult Delete(int id)
        {
            try
            {
                var target = _taskRepo.GetByIdForUser(id, GetUserId());
                if (target == null)
                {
                    return NotFound("Task not found or access denied");
                }
                _taskRepo.Delete(target);

                return Ok();
            }
            catch (Exception)
            {
                return StatusCode(500, "Failed to remove task");
            }
        }


        [HttpGet("DashboardOverview")]
        public IActionResult GetDashboardOverview()
        {
            var userId = GetUserId();
            var noDatePaged = _taskRepo.GetPage(null, userId, 1, 10);

            return Ok(new
            {
                recurringTasks = _taskRepo.GetreaccuringforToday(userId),
                todayTasks = _taskRepo.GetByDate(userId, DateTime.Today),
                noDateTasks = new
                {
                    items = noDatePaged.Items,
                    hasMore = noDatePaged.HasMore
                }
            });
        }


        [HttpPatch("{id}/status")]
        public IActionResult ToggleStatus(int id)
        {
            var task = _taskRepo.GetAssignedByIdForUser(id, GetUserId());
            if (task == null) return NotFound();

            task.Status = !task.Status;
            _taskRepo.Update(task);

            return Ok(new { task.Id, task.Status });
        }

        [HttpPost("OccuranceCheck")]
        public IActionResult OccuranceCheck([FromForm] int id, [FromForm] DateTime OccurrenceDate)
        {
            var task = _taskRepo.GetByIdForUser(id, GetUserId());
            if (task == null || task.AssignedToUID != GetUserId())
                return NotFound();

            _taskRepo.OccuranceCheck(id, OccurrenceDate);
            return Ok();
        }

        [HttpGet("overdue")]
        public IActionResult overdue([FromQuery] int page = 1, [FromQuery] int pageSize = 12)
        {
            var (items, hasMore) = _taskRepo.GetPage(true, GetUserId(), page, pageSize);
            return Ok(new { items, hasMore });
        }

        [HttpGet("upcoming")]
        public IActionResult upcoming([FromQuery] int page = 1, [FromQuery] int pageSize = 12)
        {
            var (items, hasMore) = _taskRepo.GetPage(false,GetUserId(), page, pageSize);
            return Ok(new { items, hasMore });
        }


        [HttpGet("project/{projectId}/today")]
        public IActionResult GetProjectTasksForToday(int projectId)
        {

            var userId = GetUserId();

            var tasks = _taskRepo.GetProjectTasksForToday(
                projectId,
                userId,
                DateTime.Today
            );

            var result = tasks.Select(t => new ProjectTaskViewModel
            {
                Id = t.Id,
                Title = t.Title,
                Description = t.Description,
                Status = t.Status,
                DeadLine = t.DeadLine,
                CanEdit = t.AssignedToUID == userId
            });

            return Ok(result);
        }

        [HttpGet("project/{projectId}/tasks")]
        public IActionResult GetProjectTasksPage(
    int projectId,
    [FromQuery] int page = 1,
    [FromQuery] int pageSize = 12)
        {
            if (page < 1 || pageSize < 1 || pageSize > 50)
                return BadRequest();

            var userId = GetUserId();

            var (items, hasMore) = _taskRepo.GetProjectTasksPage(
                projectId,
                userId,
                DateTime.Today,
                page,
                pageSize
            );

            var result = items.Select(t => new ProjectTaskViewModel
            {
                Id = t.Id,
                Title = t.Title,
                Description = t.Description,
                Status = t.Status,
                DeadLine = t.DeadLine,
                CanEdit = t.AssignedToUID == userId
            });

            return Ok(new
            {
                items = result,
                hasMore
            });
        }

    }
}
