
from sqlalchemy.orm import Session

from app.core.security import hash_password, verify_password
from app.models.user import User
from app.schemas.auth import UserRegister


def get_user_by_email(email: str, db: Session):
    return db.query(User).filter(
        User.email == email.lower()
    ).first()


def create_user(user_data: UserRegister, db: Session):
    user = User(
        full_name=user_data.full_name,
        email=user_data.email.lower(),
        hashed_password=hash_password(user_data.password),
        role="user",
    )

    db.add(user)
    db.commit()
    db.refresh(user)

    return user


def authenticate_user(email: str, password: str, db: Session):
    user = get_user_by_email(email, db)

    if user is None:
        return None

    if not verify_password(password, user.hashed_password):
        return None

    return user
