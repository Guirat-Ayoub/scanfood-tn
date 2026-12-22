
from datetime import datetime, timezone

from fastapi import HTTPException, status
from sqlalchemy import select
from sqlalchemy.orm import Session

from app.models.ai_conversation import AIConversation, AIMessage
from app.models.user import User
from app.services.ai_context import build_user_context
from app.services.ai_provider import GeminiProvider


def send_message(
    db: Session,
    current_user: User,
    message: str,
    conversation_id: int | None = None,
):
    try:
        if conversation_id is None:
            conversation = AIConversation(
                user_id=current_user.id,
                title=message[:60].strip(),
            )
            db.add(conversation)
            db.flush()
        else:
            statement = select(AIConversation).where(
                AIConversation.id == conversation_id,
                AIConversation.user_id == current_user.id,
            )
            conversation = db.scalar(statement)

            if conversation is None:
                raise HTTPException(
                    status_code=status.HTTP_404_NOT_FOUND,
                    detail="Conversation not found.",
                )

        history_statement = (
            select(AIMessage)
            .where(AIMessage.conversation_id == conversation.id)
            .order_by(AIMessage.created_at.desc())
            .limit(20)
        )

        previous_messages = list(
            reversed(db.scalars(history_statement).all())
        )

        conversation_history = [
            {
                "role": item.role,
                "content": item.content,
            }
            for item in previous_messages
        ]

        user_context = build_user_context(
            db=db,
            user_id=current_user.id,
        )

        provider = GeminiProvider()

        try:
            assistant_response = provider.generate_response(
                message=message,
                user_context=user_context,
                conversation_history=conversation_history,
            )
        finally:
            provider.close()

        user_message = AIMessage(
            conversation_id=conversation.id,
            role="user",
            content=message,
        )

        assistant_message = AIMessage(
            conversation_id=conversation.id,
            role="assistant",
            content=assistant_response,
        )

        conversation.updated_at = datetime.now(timezone.utc)

        db.add(user_message)
        db.add(assistant_message)
        db.commit()

        db.refresh(conversation)
        db.refresh(assistant_message)

        return conversation, assistant_message

    except HTTPException:
        db.rollback()
        raise

    except Exception as error:
        db.rollback()
        raise HTTPException(
            status_code=status.HTTP_503_SERVICE_UNAVAILABLE,
            detail="The AI assistant is temporarily unavailable.",
        ) from error
