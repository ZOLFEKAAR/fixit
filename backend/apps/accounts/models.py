import uuid

from django.contrib.auth.base_user import AbstractBaseUser
from django.db import models
from django.db.models.functions import Lower

from .managers import UserManager


class User(AbstractBaseUser):
    """Minimal account model. Profile fields are added in milestone M1."""

    class Role(models.TextChoices):
        CUSTOMER = "customer", "Customer"
        TECHNICIAN = "technician", "Technician"
        ADMIN = "admin", "Admin"

    class Status(models.TextChoices):
        ACTIVE = "active", "Active"
        SUSPENDED = "suspended", "Suspended"
        DELETED = "deleted", "Deleted"

    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    email = models.EmailField(unique=True)
    full_name = models.CharField(max_length=150)
    # NULL (not "") when missing, so several users can have no phone.
    phone = models.CharField(max_length=16, unique=True, null=True, blank=True)
    role = models.CharField(max_length=10, choices=Role, default=Role.CUSTOMER)
    status = models.CharField(max_length=9, choices=Status, default=Status.ACTIVE)
    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)

    objects = UserManager()

    USERNAME_FIELD = "email"
    EMAIL_FIELD = "email"
    REQUIRED_FIELDS = ["full_name"]

    class Meta:
        constraints = [
            models.UniqueConstraint(Lower("email"), name="user_email_ci_unique"),
            models.CheckConstraint(
                condition=models.Q(role__in=["customer", "technician", "admin"]),
                name="user_role_valid",
            ),
            models.CheckConstraint(
                condition=models.Q(status__in=["active", "suspended", "deleted"]),
                name="user_status_valid",
            ),
        ]

    def __str__(self):
        return str(self.id)

    @property
    def is_active(self):
        """Derived from `status`, so the two can never disagree."""
        return self.status == self.Status.ACTIVE

    def save(self, *args, **kwargs):
        self.email = self.email.strip().lower()
        self.phone = self.phone or None
        super().save(*args, **kwargs)
