from django.shortcuts import render
from django.contrib.auth import get_user_model
from django.http import JsonResponse, HttpResponseBadRequest, HttpResponseForbidden
from django.views.decorators.http import require_POST, require_GET
from django.contrib.auth import authenticate, login, logout
from django.contrib.auth.forms import UserCreationForm, AuthenticationForm
from django.contrib.auth.decorators import login_required
from .models import Task
from django.utils import timezone
import json


def index(request):
	User = get_user_model()
	user_count = User.objects.count()
	return render(request, 'planner/index.html', {'user_count': user_count})


def signup(request):
	return render(request, 'planner/signup.html')


def plan(request):
	return render(request, 'planner/ymain.html')


@login_required
def api_tasks(request):
	# GET: list tasks, POST: create task
	if request.method == 'GET':
		tasks = Task.objects.filter(user=request.user).order_by('done', 'due_datetime')
		data = []
		for t in tasks:
			data.append({
				'id': t.id,
				'title': t.title,
				'description': t.description,
				'due_datetime': t.due_datetime.isoformat() if t.due_datetime else None,
				'priority': t.priority,
				'done': t.done,
			})
		return JsonResponse({'tasks': data})

	if request.method == 'POST':
		try:
			payload = json.loads(request.body.decode())
			title = payload.get('title')
			description = payload.get('description', '')
			due = payload.get('due_datetime')
			priority = int(payload.get('priority', 2))
		except Exception:
			return HttpResponseBadRequest('invalid payload')
		if not title:
			return HttpResponseBadRequest('title required')
		due_dt = None
		if due:
			try:
				due_dt = timezone.datetime.fromisoformat(due)
				if timezone.is_naive(due_dt):
					due_dt = timezone.make_aware(due_dt, timezone.get_current_timezone())
			except Exception:
				due_dt = None
		t = Task.objects.create(user=request.user, title=title, description=description, due_datetime=due_dt, priority=priority)
		return JsonResponse({'id': t.id})


@require_POST
@login_required
def api_task_update(request, task_id):
	try:
		t = Task.objects.get(pk=task_id, user=request.user)
	except Task.DoesNotExist:
		return HttpResponseForbidden()
	try:
		payload = json.loads(request.body.decode())
	except Exception:
		return HttpResponseBadRequest('invalid payload')
	if 'done' in payload:
		t.done = bool(payload['done'])
	if 'title' in payload:
		t.title = payload['title']
	if 'description' in payload:
		t.description = payload['description']
	if 'priority' in payload:
		t.priority = int(payload['priority'])
	if 'due_datetime' in payload:
		try:
			due_dt = timezone.datetime.fromisoformat(payload['due_datetime'])
			if timezone.is_naive(due_dt):
				due_dt = timezone.make_aware(due_dt, timezone.get_current_timezone())
			t.due_datetime = due_dt
		except Exception:
			pass
	t.save()
	return JsonResponse({'ok': True})


@require_POST
@login_required
def api_task_delete(request, task_id):
	try:
		t = Task.objects.get(pk=task_id, user=request.user)
		t.delete()
		return JsonResponse({'ok': True})
	except Task.DoesNotExist:
		return HttpResponseForbidden()


def register_view(request):
	if request.method == 'POST':
		# expect JSON body with username, password1, password2 and optional nick
		try:
			payload = json.loads(request.body.decode())
		except Exception:
			return HttpResponseBadRequest('invalid payload')
		username = payload.get('username')
		password1 = payload.get('password1')
		password2 = payload.get('password2')
		nick = payload.get('nick') or payload.get('username')
		if not username or not password1 or not password2:
			return HttpResponseBadRequest('missing fields')
		form = UserCreationForm({'username': username, 'password1': password1, 'password2': password2})
		if form.is_valid():
			user = form.save()
			# create profile with nick
			from .models import Profile
			try:
				Profile.objects.create(user=user, nick=nick)
			except Exception:
				user.delete()
				return JsonResponse({'errors': 'nick already taken or invalid'}, status=400)
			login(request, user)
			return JsonResponse({'ok': True})
		else:
			return JsonResponse({'errors': form.errors}, status=400)
	return JsonResponse({'error': 'use POST'}, status=405)


def login_view(request):
	if request.method == 'POST':
		form = AuthenticationForm(request, data=request.POST)
		if form.is_valid():
			user = form.get_user()
			login(request, user)
			return JsonResponse({'ok': True})
		return JsonResponse({'errors': form.errors}, status=400)
	return JsonResponse({'error': 'use POST'}, status=405)


@require_POST
def logout_view(request):
	logout(request)
	return JsonResponse({'ok': True})
