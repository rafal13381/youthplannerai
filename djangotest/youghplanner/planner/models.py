from django.db import models
from django.conf import settings


class Task(models.Model):
	user = models.ForeignKey(settings.AUTH_USER_MODEL, on_delete=models.CASCADE, related_name='tasks')
	title = models.CharField(max_length=255)
	description = models.TextField(blank=True)
	due_datetime = models.DateTimeField(null=True, blank=True)
	priority = models.PositiveSmallIntegerField(default=2)
	done = models.BooleanField(default=False)
	created_at = models.DateTimeField(auto_now_add=True)
	updated_at = models.DateTimeField(auto_now=True)

	class Meta:
		ordering = ['done', 'due_datetime', '-priority', 'created_at']

	def __str__(self):
		return f"{self.title} ({'done' if self.done else 'todo'})"



class Profile(models.Model):
    user = models.OneToOneField(settings.AUTH_USER_MODEL, on_delete=models.CASCADE, related_name='profile')
    nick = models.CharField(max_length=30, unique=True)

    def __str__(self):
        return f"{self.nick} ({self.user})"
