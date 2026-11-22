using Canopy.Models;
using System.Threading.Tasks;

namespace Canopy.Repositories
{
    public interface ITasksRepository
    {
        List<PlannedTask> GetAllByUser(int userId);
        List<PlannedTask> GetByDate(int userId, DateTime date);
        List<PlannedTask> GetWithoutDate(int userId);
        List<PlannedTask> Getreaccuring(int userId);
        List<PlannedTask> GetreaccuringforToday(int userId);
        DashboardViewData GetDashboardStats(int userId);
        List<int> GetAllUserIdsWithTasks();
        PlannedTask? GetByIdForUser(int id, int userId);
        PlannedTask? GetAssignedByIdForUser(int id, int userId);
        (List<PlannedTask> Items, bool HasMore) GetPage(bool? isOverdue, int userId, int page, int pageSize);
        List<PlannedTask> GetByProjectId(int projectId, int userId);
        List<PlannedTask> GetProjectTasksForToday(int projectId, int userId, DateTime date);
        (List<PlannedTask> Items, bool HasMore) GetProjectTasksPage(int projectId, int userId, DateTime date, int page, int pageSize);
        PlannedTask Create(PlannedTask task);
        PlannedTask Update(PlannedTask task);
        void Delete(PlannedTask task);
        void AddRange(List<PlannedTask> task);
        void RemoveRange(List<PlannedTask> task);
        void OccuranceCheck(int id, DateTime OccurrenceDate);


    }
}
