SET FOREIGN_KEY_CHECKS=0;

CREATE TABLE IF NOT EXISTS `ib_infos_groups` (
  `id` int(8) NOT NULL AUTO_INCREMENT,
  `info_id` int(8) NOT NULL DEFAULT '0',
  `group_id` int(8) NOT NULL DEFAULT '0',
  `created` datetime DEFAULT NULL,
  `modified` datetime DEFAULT NULL,
  `comment` text,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

CREATE TABLE IF NOT EXISTS `ib_groups_courses` (
  `id` int(8) NOT NULL AUTO_INCREMENT,
  `group_id` int(8) NOT NULL DEFAULT '0',
  `course_id` int(8) NOT NULL DEFAULT '0',
  `started` date DEFAULT NULL,
  `ended` date DEFAULT NULL,
  `created` datetime DEFAULT NULL,
  `modified` datetime DEFAULT NULL,
  `comment` text,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

SET FOREIGN_KEY_CHECKS=1;

ALTER TABLE ib_courses ADD COLUMN introduction text AFTER title;
ALTER TABLE ib_contents ADD COLUMN file_name varchar(200) AFTER url;

ALTER TABLE ib_contents ADD COLUMN status int(1) NOT NULL DEFAULT '1' AFTER pass_rate;
ALTER TABLE ib_contents ADD question_count int(8) AFTER pass_rate;

UPDATE ib_contents SET status = 1 WHERE status IS NULL;

ALTER TABLE ib_users_groups  ADD UNIQUE INDEX uk_user_group(user_id, group_id);
ALTER TABLE ib_users_courses ADD UNIQUE INDEX uk_user_course(user_id, course_id);
-- 2026-09-21 不整合修正: ib_records に group_id カラムは存在しないためインデックス作成行を削除
-- ALTER TABLE ib_records ADD INDEX idx_group_course_user_content_id(group_id, course_id, user_id, content_id);
ALTER TABLE ib_records ADD INDEX idx_created(created);

ALTER TABLE ib_contents ADD COLUMN wrong_mode int(1) NOT NULL DEFAULT 1 AFTER question_count;

ALTER TABLE ib_contents_questions MODIFY options varchar(2000);
ALTER TABLE ib_records_questions MODIFY answer varchar(2000);

ALTER TABLE ib_users MODIFY COLUMN created datetime DEFAULT NULL;
ALTER TABLE ib_users_courses MODIFY COLUMN created datetime DEFAULT NULL;
ALTER TABLE ib_users_groups MODIFY COLUMN created datetime DEFAULT NULL;
ALTER TABLE ib_groups_courses MODIFY COLUMN created datetime DEFAULT NULL;
ALTER TABLE ib_records_questions MODIFY COLUMN created datetime DEFAULT NULL;

CREATE TABLE IF NOT EXISTS `ib_user_tokens` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `user_id` int(11) NOT NULL,
  `token_type` varchar(20) NOT NULL COMMENT 'remember / trusted_device',
  `token_selector` varchar(32) NOT NULL COMMENT 'Cookie公開部（検索用）',
  `token_hash` varchar(255) NOT NULL COMMENT 'Cookie秘密部のハッシュ',
  `expired` datetime NOT NULL,
  `last_used` datetime DEFAULT NULL,
  `revoked` datetime DEFAULT NULL,
  `user_ip` varchar(50) DEFAULT NULL,
  `user_agent` varchar(1000) DEFAULT NULL,
  `created` datetime DEFAULT NULL,
  `modified` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_token_selector` (`token_selector`),
  KEY `idx_user_type` (`user_id`, `token_type`),
  KEY `idx_expired` (`expired`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

-- ----------------------------
-- Table structure for `ib_cake_sessions`
-- ----------------------------
CREATE TABLE IF NOT EXISTS `ib_cake_sessions` (
  `id` varchar(255) NOT NULL DEFAULT '',
  `data` mediumtext NOT NULL,
  `expires` int(11) DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ----------------------------
-- Table structure for `ib_config_overrides`
-- ----------------------------
CREATE TABLE IF NOT EXISTS `ib_config_overrides` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `config_key` varchar(100) NOT NULL COMMENT 'ib_config.phpのキー名',
  `config_value` text NOT NULL COMMENT '正規化済み値（型はスキーマ定義に従う）',
  `created` datetime DEFAULT NULL,
  `modified` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_config_key` (`config_key`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ----------------------------
-- Table structure for `ib_content_images`（画像とコンテンツの参照関係）
-- ----------------------------
CREATE TABLE IF NOT EXISTS `ib_content_images` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `content_id` int(11) NOT NULL DEFAULT '0',
  `course_id` int(11) NOT NULL DEFAULT '0',
  `file_name` varchar(255) NOT NULL DEFAULT '',
  `created` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_content_images_file_name` (`file_name`),
  KEY `idx_content_images_content_id` (`content_id`),
  KEY `idx_content_images_course_id` (`course_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 2026-09-29 追加: ユーザ有効フラグ
ALTER TABLE ib_users ADD COLUMN is_active tinyint(1) NOT NULL DEFAULT '1' AFTER deleted;

-- 2026-10-28 修正: 長文（リッチテキスト本文など）を保存できるよう mediumtext に統一
ALTER TABLE ib_contents MODIFY body mediumtext;
ALTER TABLE ib_contents MODIFY comment mediumtext;
ALTER TABLE ib_contents_questions MODIFY body mediumtext NOT NULL;
-- explain は MariaDB / MySQL の予約語のため、識別子として引用する
ALTER TABLE ib_contents_questions MODIFY `explain` mediumtext;
ALTER TABLE ib_contents_questions MODIFY comment mediumtext;
ALTER TABLE ib_courses MODIFY introduction mediumtext;
ALTER TABLE ib_courses MODIFY comment mediumtext;
ALTER TABLE ib_infos MODIFY body mediumtext;
ALTER TABLE ib_users MODIFY comment mediumtext;
ALTER TABLE ib_groups MODIFY comment mediumtext;
ALTER TABLE ib_users_groups MODIFY comment mediumtext;
ALTER TABLE ib_users_courses MODIFY comment mediumtext;
ALTER TABLE ib_groups_courses MODIFY comment mediumtext;
ALTER TABLE ib_infos_groups MODIFY comment mediumtext;
ALTER TABLE ib_cake_sessions MODIFY data mediumtext NOT NULL;

-- 2026-10-20 追加: カスタム受験（練習）設定と問題カテゴリ
ALTER TABLE ib_contents ADD COLUMN allow_custom_test tinyint(1) NOT NULL DEFAULT '0' AFTER question_count;
ALTER TABLE ib_contents ADD COLUMN practice_timelimit_max int(8) DEFAULT NULL AFTER allow_custom_test;
ALTER TABLE ib_contents_questions ADD COLUMN category varchar(100) DEFAULT NULL AFTER title;
ALTER TABLE ib_contents_questions ADD INDEX idx_content_category (content_id, category);

# 管理者アカウントのパスワードの復旧方法
# 1. UPDATE文の前の#を削除し、「復旧したい管理者のログインID」と「パスワード」を対象のものに置換します。
# 2. ファイルを保存後、ブラウザで /update を実行します。
# 3. #を元の状態に戻し、ファイルを保存します。
#UPDATE ib_users SET `password` = SHA1(CONCAT('%salt%', '新しいパスワード')) WHERE username = '復旧したい管理者のログインID';

