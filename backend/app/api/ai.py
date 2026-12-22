
from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy import select
from sqlalchemy.orm import Session

from app.core.database import get_db
from app.core.dependencies import get_current_user
from app.models.ai_conversation import AIConversation
from app.schemas.ai import (
    AIConversationCreate,
    AIConversationDetailResponse,
    AIConversationResponse,
)
from app.models.user import User
from app.schemas.ai import AIChatRequest, AIChatResponse, AIMessageResponse
from app.services.ai_chat import send_message


router = APIRouter(prefix="/ai", tags=["AI Assistant"])


@router.post(
    "/conversations",
    response_model=AIConversationResponse,
    status_code=status.HTTP_201_CREATED,
)
def create_conversation(
    conversation_data: AIConversationCreate,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
):
    conversation = AIConversation(
        user_id=current_user.id,
        title=conversation_data.title,
    )

    db.add(conversation)
    db.commit()
    db.refresh(conversation)

    return conversation


@router.get(
    "/conversations",
    response_model=list[AIConversationResponse],
)
def get_conversations(
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
):
    statement = (
        select(AIConversation)
        .where(AIConversation.user_id == current_user.id)
        .order_by(AIConversation.updated_at.desc())
    )

    return db.scalars(statement).all()


@router.get(
    "/conversations/{conversation_id}",
    response_model=AIConversationDetailResponse,
)
def get_conversation(
    conversation_id: int,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
):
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

    return conversation


@router.delete(
    "/conversations/{conversation_id}",
    status_code=status.HTTP_204_NO_CONTENT,
)
def delete_conversation(
    conversation_id: int,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
):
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

    db.delete(conversation)
    db.commit()
@router.post(
    "/chat",
    response_model=AIChatResponse,
)
def chat(
    chat_data: AIChatRequest,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
):
    conversation, assistant_message = send_message(
        db=db,
        current_user=current_user,
        message=chat_data.message,
        conversation_id=chat_data.conversation_id,
    )

    return AIChatResponse(
        conversation_id=conversation.id,
        message=AIMessageResponse.model_validate(assistant_message),
    )