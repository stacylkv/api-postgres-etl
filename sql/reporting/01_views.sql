-- Reporting layer
-- Views and queries ready for a BI tool or stakeholder handoff.

-- Posts with author name and comment count
CREATE OR REPLACE VIEW v_posts_summary AS
SELECT
    p.id                          AS post_id,
    p.title,
    u.username                    AS author,
    u.email                       AS author_email,
    p.reactions,
    COUNT(c.id)                   AS comment_count
FROM posts p
JOIN users   u ON u.id = p.user_id
LEFT JOIN comments c ON c.post_id = p.id
GROUP BY p.id, p.title, u.username, u.email, p.reactions;


-- Most active users by post count
CREATE OR REPLACE VIEW v_user_activity AS
SELECT
    u.id,
    u.username,
    COUNT(DISTINCT p.id)  AS post_count,
    COUNT(DISTINCT c.id)  AS comment_count
FROM users u
LEFT JOIN posts    p ON p.user_id = u.id
LEFT JOIN comments c ON c.user_id = u.id
GROUP BY u.id, u.username
ORDER BY post_count DESC;
