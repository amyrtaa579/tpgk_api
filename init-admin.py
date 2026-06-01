import asyncio
from app.core.jwt import get_password_hash
from app.infrastructure.models import UserModel
from app.infrastructure.database import async_session_maker
from sqlalchemy import select

async def init():
    async with async_session_maker() as s:
        r = await s.execute(select(UserModel).where(UserModel.username == 'admin'))
        if not r.scalar_one_or_none():
            s.add(UserModel(email='luxidianlux@gmail.com', username='admin', hashed_password=get_password_hash('gogogo'), is_active=True, is_superuser=True))
            await s.commit()
            print('=== Admin created! ===')
        else:
            print('=== Admin exists ===')
asyncio.run(init())
