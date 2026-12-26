from django.db import IntegrityError, transaction
from django.test import TestCase

from .models import User


class UserModelTests(TestCase):
    def make_user(self, email="user@example.com", **fields):
        fields.setdefault("full_name", "Test User")
        return User.objects.create_user(email, "a-strong-test-password", **fields)

    def test_new_user_is_an_active_customer_with_a_hashed_password(self):
        user = self.make_user()
        self.assertEqual(user.role, User.Role.CUSTOMER)
        self.assertTrue(user.is_active)
        self.assertNotEqual(user.password, "a-strong-test-password")
        self.assertTrue(user.check_password("a-strong-test-password"))

    def test_email_is_unique_ignoring_case(self):
        self.make_user("User@Example.com")
        with self.assertRaises(IntegrityError), transaction.atomic():
            self.make_user("user@example.COM")

    def test_login_lookup_ignores_case(self):
        user = self.make_user()
        self.assertEqual(User.objects.get_by_natural_key("USER@example.com"), user)

    def test_several_users_may_have_no_phone(self):
        self.make_user("a@example.com", phone="")
        self.make_user("b@example.com", phone="")
        self.assertEqual(User.objects.filter(phone__isnull=True).count(), 2)

    def test_database_rejects_an_unknown_role(self):
        with self.assertRaises(IntegrityError), transaction.atomic():
            self.make_user(role="owner")

    def test_suspended_user_is_not_active(self):
        self.assertFalse(self.make_user(status=User.Status.SUSPENDED).is_active)

    def test_superuser_is_an_admin(self):
        admin = User.objects.create_superuser(
            "admin@example.com", "a-strong-test-password", full_name="Admin"
        )
        self.assertEqual(admin.role, User.Role.ADMIN)

    def test_arabic_names_are_stored_correctly(self):
        user = self.make_user(full_name="محمد")
        user.refresh_from_db()
        self.assertEqual(user.full_name, "محمد")
