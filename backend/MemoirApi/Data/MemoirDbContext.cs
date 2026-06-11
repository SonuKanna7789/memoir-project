using Microsoft.EntityFrameworkCore;
using MemoirApi.Models;

namespace MemoirApi.Data;

public class MemoirDbContext : DbContext
{
    public MemoirDbContext(DbContextOptions<MemoirDbContext> options) : base(options) { }

    public DbSet<User> Users => Set<User>();
    public DbSet<Memory> Memories => Set<Memory>();
    public DbSet<FinanceRecord> FinanceRecords => Set<FinanceRecord>();
    public DbSet<Medicine> Medicines => Set<Medicine>();
    public DbSet<EmergencyContact> EmergencyContacts => Set<EmergencyContact>();
    public DbSet<VaultEntry> VaultEntries => Set<VaultEntry>();
    public DbSet<ChittiGroup> ChittiGroups => Set<ChittiGroup>();
    public DbSet<ChittiMember> ChittiMembers => Set<ChittiMember>();
    public DbSet<ChittiPayment> ChittiPayments => Set<ChittiPayment>();

    protected override void OnModelCreating(ModelBuilder modelBuilder)
    {
        base.OnModelCreating(modelBuilder);

        // User
        modelBuilder.Entity<User>(entity =>
        {
            entity.HasIndex(u => u.Email).IsUnique();
            entity.Property(u => u.Email).HasMaxLength(256);
            entity.Property(u => u.FullName).HasMaxLength(200);
        });

        // Memory
        modelBuilder.Entity<Memory>(entity =>
        {
            entity.HasOne(m => m.User)
                  .WithMany(u => u.Memories)
                  .HasForeignKey(m => m.UserId)
                  .OnDelete(DeleteBehavior.Cascade);

            entity.Property(m => m.Title).HasMaxLength(500);
            entity.HasIndex(m => new { m.UserId, m.Date });
        });

        // FinanceRecord
        modelBuilder.Entity<FinanceRecord>(entity =>
        {
            entity.HasOne(f => f.User)
                  .WithMany(u => u.FinanceRecords)
                  .HasForeignKey(f => f.UserId)
                  .OnDelete(DeleteBehavior.Cascade);

            entity.Property(f => f.Amount).HasColumnType("decimal(18,2)");
            entity.Property(f => f.Currency).HasMaxLength(10);
            entity.Property(f => f.PersonName).HasMaxLength(200);
            entity.HasIndex(f => new { f.UserId, f.Date });
        });

        // Medicine
        modelBuilder.Entity<Medicine>(entity =>
        {
            entity.HasOne(m => m.User)
                  .WithMany(u => u.Medicines)
                  .HasForeignKey(m => m.UserId)
                  .OnDelete(DeleteBehavior.Cascade);

            entity.Property(m => m.Name).HasMaxLength(200);
            entity.Property(m => m.Dosage).HasMaxLength(100);
        });

        // EmergencyContact
        modelBuilder.Entity<EmergencyContact>(entity =>
        {
            entity.HasOne(e => e.User)
                  .WithMany(u => u.EmergencyContacts)
                  .HasForeignKey(e => e.UserId)
                  .OnDelete(DeleteBehavior.Cascade);

            entity.Property(e => e.Name).HasMaxLength(200);
            entity.Property(e => e.Phone).HasMaxLength(20);
            entity.Property(e => e.Relation).HasMaxLength(100);
        });

        // VaultEntry
        modelBuilder.Entity<VaultEntry>(entity =>
        {
            entity.HasOne(v => v.User)
                  .WithMany(u => u.VaultEntries)
                  .HasForeignKey(v => v.UserId)
                  .OnDelete(DeleteBehavior.Cascade);

            entity.Property(v => v.Platform).HasMaxLength(200);
            entity.Property(v => v.Username).HasMaxLength(200);
        });

        // ChittiGroup
        modelBuilder.Entity<ChittiGroup>(entity =>
        {
            entity.HasOne(g => g.User)
                  .WithMany()
                  .HasForeignKey(g => g.UserId)
                  .OnDelete(DeleteBehavior.Cascade);

            entity.Property(g => g.Name).HasMaxLength(200);
            entity.Property(g => g.MyRole).HasMaxLength(50);
            entity.Property(g => g.MonthlyAmount).HasColumnType("decimal(18,2)");
            entity.HasIndex(g => g.UserId);
        });

        // ChittiMember
        modelBuilder.Entity<ChittiMember>(entity =>
        {
            entity.HasOne(m => m.Group)
                  .WithMany(g => g.Members)
                  .HasForeignKey(m => m.GroupId)
                  .OnDelete(DeleteBehavior.Cascade);

            entity.Property(m => m.Name).HasMaxLength(200);
            entity.Property(m => m.Phone).HasMaxLength(20);
        });

        // ChittiPayment
        modelBuilder.Entity<ChittiPayment>(entity =>
        {
            entity.HasOne(p => p.Group)
                  .WithMany(g => g.Payments)
                  .HasForeignKey(p => p.GroupId)
                  .OnDelete(DeleteBehavior.Cascade);

            entity.Property(p => p.MemberName).HasMaxLength(200);
            entity.Property(p => p.AmountPaid).HasColumnType("decimal(18,2)");
        });
    }

    public override int SaveChanges()
    {
        UpdateTimestamps();
        return base.SaveChanges();
    }

    public override Task<int> SaveChangesAsync(CancellationToken cancellationToken = default)
    {
        UpdateTimestamps();
        return base.SaveChangesAsync(cancellationToken);
    }

    private void UpdateTimestamps()
    {
        var entries = ChangeTracker.Entries<BaseEntity>()
            .Where(e => e.State == EntityState.Modified);

        foreach (var entry in entries)
        {
            entry.Entity.UpdatedAt = DateTime.UtcNow;
        }
    }
}
