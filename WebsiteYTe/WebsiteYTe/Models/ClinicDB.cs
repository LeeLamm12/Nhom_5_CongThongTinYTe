using System;
using System.ComponentModel.DataAnnotations.Schema;
using System.Data.Entity;
using System.Linq;

namespace WebsiteYTe.Models
{
    public partial class ClinicDB : DbContext
    {
        public ClinicDB()
            : base("name=ClinicDB")
        {
        }

        public virtual DbSet<Appointments> Appointments { get; set; }
        public virtual DbSet<Departments> Departments { get; set; }
        public virtual DbSet<DiagnosticScans> DiagnosticScans { get; set; }
        public virtual DbSet<Doctors> Doctors { get; set; }
        public virtual DbSet<MedicalRecords> MedicalRecords { get; set; }
        public virtual DbSet<News> News { get; set; }
        public virtual DbSet<Patient> Patients { get; set; }
        public virtual DbSet<Services> Services { get; set; }
        public virtual DbSet<User> Users { get; set; }

        protected override void OnModelCreating(DbModelBuilder modelBuilder)
        {
            modelBuilder.Entity<Appointments>()
                .Property(e => e.ScheduledAt)
                .HasPrecision(0);

            modelBuilder.Entity<Appointments>()
                .Property(e => e.Status)
                .IsUnicode(false);

            modelBuilder.Entity<Appointments>()
                .Property(e => e.CancelledBy)
                .IsUnicode(false);

            modelBuilder.Entity<Appointments>()
                .HasMany(e => e.MedicalRecords)
                .WithRequired(e => e.Appointments)
                .WillCascadeOnDelete(false);

            modelBuilder.Entity<Departments>()
                .HasMany(e => e.Doctors)
                .WithRequired(e => e.Departments)
                .WillCascadeOnDelete(false);

            modelBuilder.Entity<DiagnosticScans>()
                .Property(e => e.Status)
                .IsUnicode(false);

            modelBuilder.Entity<DiagnosticScans>()
                .Property(e => e.ScannedAt)
                .HasPrecision(0);

            modelBuilder.Entity<DiagnosticScans>()
                .Property(e => e.ReviewedAt)
                .HasPrecision(0);

            modelBuilder.Entity<Doctors>()
                .Property(e => e.LicenseNumber)
                .IsUnicode(false);

            modelBuilder.Entity<Doctors>()
                .HasMany(e => e.Appointments)
                .WithRequired(e => e.Doctors)
                .WillCascadeOnDelete(false);

            modelBuilder.Entity<MedicalRecords>()
                .Property(e => e.CreatedAt)
                .HasPrecision(0);

            modelBuilder.Entity<MedicalRecords>()
                .Property(e => e.UpdatedAt)
                .HasPrecision(0);

            modelBuilder.Entity<MedicalRecords>()
                .HasMany(e => e.DiagnosticScans)
                .WithRequired(e => e.MedicalRecords)
                .WillCascadeOnDelete(false);

            modelBuilder.Entity<News>()
                .Property(e => e.PostedAt)
                .HasPrecision(0);

            modelBuilder.Entity<Patient>()
                .Property(e => e.Phone)
                .IsUnicode(false);

            modelBuilder.Entity<Patient>()
                .Property(e => e.BloodType)
                .IsUnicode(false);

            modelBuilder.Entity<Patient>()
                .HasMany(e => e.Appointments)
                .WithRequired(e => e.Patients)
                .WillCascadeOnDelete(false);

            modelBuilder.Entity<Services>()
                .Property(e => e.Price)
                .HasPrecision(12, 0);

            modelBuilder.Entity<Services>()
                .HasMany(e => e.Appointments)
                .WithRequired(e => e.Services)
                .WillCascadeOnDelete(false);

            modelBuilder.Entity<User>()
                .Property(e => e.PasswordHash)
                .IsUnicode(false);

            modelBuilder.Entity<User>()
                .Property(e => e.PasswordSalt)
                .IsUnicode(false);

            modelBuilder.Entity<User>()
                .Property(e => e.Role)
                .IsUnicode(false);

            modelBuilder.Entity<User>()
                .Property(e => e.LockoutUntil)
                .HasPrecision(0);

            modelBuilder.Entity<User>()
                .HasMany(e => e.Doctors)
                .WithRequired(e => e.Users)
                .WillCascadeOnDelete(false);

            modelBuilder.Entity<User>()
                .HasMany(e => e.News)
                .WithRequired(e => e.Users)
                .HasForeignKey(e => e.AuthorUserId)
                .WillCascadeOnDelete(false);

            modelBuilder.Entity<User>()
                .HasMany(e => e.Patients)
                .WithRequired(e => e.User)
                .WillCascadeOnDelete(false);
        }
    }
}
