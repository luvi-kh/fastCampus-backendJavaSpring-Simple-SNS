-- 1. 기본 유저 생성 (아이디/비밀번호 동일)
-- testuser / testuser
INSERT INTO "user" (user_name, password, role, registered_at, updated_at)
VALUES (
    'testuser',
    '$2a$10$H7Ot91lyloQmZpnpEvSGweSDe6UMRgU6lXz81Yb.ZcHejM11ljqrG',
    'USER',
    NOW(),
    NOW()
)
ON CONFLICT (user_name) DO NOTHING;

-- admin / admin
INSERT INTO "user" (user_name, password, role, registered_at, updated_at)
VALUES (
    'admin',
    '$2a$10$heb7Dr5EC7/lghYnw01fQuenzcjjL5pyRQn4i7lI3xq.YWIvg5ofC',
    'ADMIN',
    NOW(),
    NOW()
)
ON CONFLICT (user_name) DO NOTHING;

-- 2. 샘플 게시글(post) 생성
INSERT INTO post (title, body, user_id, registered_at, updated_at)
SELECT '첫 번째 테스트 게시글입니다', '안녕하세요! testuser가 작성한 샘플 게시글 내용입니다.', u.id, NOW(), NOW()
FROM "user" u
WHERE u.user_name = 'testuser'
  AND NOT EXISTS (SELECT 1 FROM post WHERE title = '첫 번째 테스트 게시글입니다');

INSERT INTO post (title, body, user_id, registered_at, updated_at)
SELECT '공지사항: Simple SNS 로컬 환경 안내', 'admin 계정이 작성한 공지 게시글입니다. 댓글과 좋아요를 테스트해 보세요!', u.id, NOW(), NOW()
FROM "user" u
WHERE u.user_name = 'admin'
  AND NOT EXISTS (SELECT 1 FROM post WHERE title = '공지사항: Simple SNS 로컬 환경 안내');

-- 3. 샘플 댓글(comment) 생성 (admin이 testuser의 글에 댓글 작성)
INSERT INTO comment (comment, post_id, user_id, registered_at, updated_at)
SELECT '좋은 글 잘 읽었습니다! 샘플 댓글입니다.', p.id, u.id, NOW(), NOW()
FROM post p, "user" u
WHERE p.title = '첫 번째 테스트 게시글입니다'
  AND u.user_name = 'admin'
  AND NOT EXISTS (SELECT 1 FROM comment WHERE comment = '좋은 글 잘 읽었습니다! 샘플 댓글입니다.');

-- 4. 샘플 좋아요(like) 생성 (admin이 testuser의 글에 좋아요 클릭)
INSERT INTO "like" (post_id, user_id, registered_at, updated_at)
SELECT p.id, u.id, NOW(), NOW()
FROM post p, "user" u
WHERE p.title = '첫 번째 테스트 게시글입니다'
  AND u.user_name = 'admin'
  AND NOT EXISTS (SELECT 1 FROM "like" l WHERE l.post_id = p.id AND l.user_id = u.id);

-- 5. 샘플 알림(alarm) 생성 (testuser에게 도착한 댓글/좋아요 알림)
INSERT INTO alarm (alarm_type, args, user_id, registered_at, updated_at)
SELECT
    'NEW_COMMENT_ON_POST',
    jsonb_build_object('fromUserId', admin_u.id, 'targetId', p.id),
    owner_u.id,
    NOW(),
    NOW()
FROM post p, "user" owner_u, "user" admin_u
WHERE p.title = '첫 번째 테스트 게시글입니다'
  AND owner_u.user_name = 'testuser'
  AND admin_u.user_name = 'admin'
  AND NOT EXISTS (SELECT 1 FROM alarm WHERE user_id = owner_u.id AND alarm_type = 'NEW_COMMENT_ON_POST');

INSERT INTO alarm (alarm_type, args, user_id, registered_at, updated_at)
SELECT
    'NEW_LIKE_ON_POST',
    jsonb_build_object('fromUserId', admin_u.id, 'targetId', p.id),
    owner_u.id,
    NOW(),
    NOW()
FROM post p, "user" owner_u, "user" admin_u
WHERE p.title = '첫 번째 테스트 게시글입니다'
  AND owner_u.user_name = 'testuser'
  AND admin_u.user_name = 'admin'
  AND NOT EXISTS (SELECT 1 FROM alarm WHERE user_id = owner_u.id AND alarm_type = 'NEW_LIKE_ON_POST');
