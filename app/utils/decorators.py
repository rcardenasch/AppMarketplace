from functools import wraps
from flask import abort
from flask_login import current_user, login_required


def roles_required(*roles):
    """Autoriza por pertenencia a cualquiera de los roles, no solo por el rol principal."""
    allowed = {str(role).upper() for role in roles}

    def decorator(view):
        @wraps(view)
        @login_required
        def wrapped(*args, **kwargs):
            if not current_user.is_authenticated:
                abort(403)
            if not any(current_user.has_role(role) for role in allowed):
                abort(403)
            return view(*args, **kwargs)
        return wrapped
    return decorator
