from .analytics import bp as analytics_bp
from .auth import bp as auth_bp
from .categories import bp as categories_bp
from .notifications import bp as notifications_bp
from .priority import bp as priority_bp
from .scheduler import bp as scheduler_bp
from .subscriptions import bp as subscriptions_bp
from .tasks import bp as tasks_bp
from .voice import bp as voice_bp

all_blueprints = [auth_bp, tasks_bp, categories_bp, priority_bp, scheduler_bp,
                  voice_bp, analytics_bp, subscriptions_bp, notifications_bp]
