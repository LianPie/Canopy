using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace Canopy.Migrations
{
    /// <inheritdoc />
    public partial class cascadeDelTaskOccurance : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropForeignKey(
                name: "FK_PlannedTaskOccurrence_Task",
                table: "TaskOccurrence");

            migrationBuilder.AddForeignKey(
                name: "FK_PlannedTaskOccurrence_Task",
                table: "TaskOccurrence",
                column: "TaskOccurrence_Task",
                principalTable: "PlannedTask",
                principalColumn: "Task_Id",
                onDelete: ReferentialAction.Cascade);
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropForeignKey(
                name: "FK_PlannedTaskOccurrence_Task",
                table: "TaskOccurrence");

            migrationBuilder.AddForeignKey(
                name: "FK_PlannedTaskOccurrence_Task",
                table: "TaskOccurrence",
                column: "TaskOccurrence_Task",
                principalTable: "PlannedTask",
                principalColumn: "Task_Id",
                onDelete: ReferentialAction.Restrict);
        }
    }
}
