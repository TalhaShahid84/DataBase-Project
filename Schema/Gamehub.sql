DROP TABLE IF EXISTS user_role;
DROP TABLE IF EXISTS role;
DROP TABLE IF EXISTS user_game_preference;
DROP TABLE IF EXISTS moderation_action;
DROP TABLE IF EXISTS report;
DROP TABLE IF EXISTS event_registration;
DROP TABLE IF EXISTS game_event;
DROP TABLE IF EXISTS reaction;
DROP TABLE IF EXISTS comment;
DROP TABLE IF EXISTS post;
DROP TABLE IF EXISTS membership;
DROP TABLE IF EXISTS community;
DROP TABLE IF EXISTS game_genre;
DROP TABLE IF EXISTS genre;
DROP TABLE IF EXISTS game;
DROP TABLE IF EXISTS user_profile;
DROP TABLE IF EXISTS user_account;


CREATE TABLE user_account(
    user_id SERIAL PRIMARY KEY,
    username VARCHAR(50) NOT NULL UNIQUE,
    email VARCHAR(254) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    account_status VARCHAR(20) NOT NULL DEFAULT 'Active'
        CHECK (account_status IN ('Active', 'Suspended', 'Deleted')),
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    last_login_at TIMESTAMP
);

CREATE TABLE user_profile(
    user_id INT PRIMARY KEY REFERENCES user_account(user_id) ON DELETE CASCADE,
    display_name VARCHAR(80) NOT NULL,
    bio VARCHAR(500),
    profile_picture_url VARCHAR(500),
    country VARCHAR(100),
    date_of_birth DATE
);

CREATE TABLE game(
    game_id SERIAL PRIMARY KEY,
    game_name VARCHAR(150) NOT NULL UNIQUE,
    description TEXT,
    developer VARCHAR(150),
    release_date DATE,
    cover_image_url VARCHAR(500)
);

CREATE TABLE genre(
    genre_id SERIAL PRIMARY KEY,
    genre_name VARCHAR(80) NOT NULL UNIQUE,
    description VARCHAR(500)
);

CREATE TABLE game_genre(
    game_id INT NOT NULL REFERENCES game(game_id) ON DELETE CASCADE,
    genre_id INT NOT NULL REFERENCES genre(genre_id) ON DELETE CASCADE,
    PRIMARY KEY(game_id, genre_id)
);

CREATE TABLE community(
    community_id SERIAL PRIMARY KEY,
    community_name VARCHAR(120) NOT NULL UNIQUE,
    description TEXT,
    created_by_user_id INT NOT NULL REFERENCES user_account(user_id),
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE membership(
    user_id INT NOT NULL REFERENCES user_account(user_id) ON DELETE CASCADE,
    community_id INT NOT NULL REFERENCES community(community_id) ON DELETE CASCADE,
    membership_role VARCHAR(20) NOT NULL DEFAULT 'Member'
        CHECK (membership_role IN ('Member', 'Moderator', 'Owner')),
    joined_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    membership_status VARCHAR(20) NOT NULL DEFAULT 'Active'
        CHECK (membership_status IN ('Active', 'Muted', 'Banned')),
    PRIMARY KEY(user_id, community_id)
);

CREATE TABLE post(
    post_id SERIAL PRIMARY KEY,
    user_id INT NOT NULL REFERENCES user_account(user_id),
    community_id INT NOT NULL REFERENCES community(community_id) ON DELETE CASCADE,
    title VARCHAR(200) NOT NULL,
    content TEXT NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP,
    post_status VARCHAR(20) NOT NULL DEFAULT 'Published'
        CHECK (post_status IN ('Published', 'Hidden', 'Removed'))
);

CREATE TABLE comment(
    comment_id SERIAL PRIMARY KEY,
    post_id INT NOT NULL REFERENCES post(post_id) ON DELETE CASCADE,
    user_id INT NOT NULL REFERENCES user_account(user_id),
    parent_comment_id INT REFERENCES comment(comment_id) ON DELETE SET NULL,
    content TEXT NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP,
    comment_status VARCHAR(20) NOT NULL DEFAULT 'Visible'
        CHECK (comment_status IN ('Visible', 'Hidden', 'Removed'))
);

CREATE TABLE reaction(
    reaction_id SERIAL PRIMARY KEY,
    user_id INT NOT NULL REFERENCES user_account(user_id) ON DELETE CASCADE,
    post_id INT REFERENCES post(post_id) ON DELETE CASCADE,
    comment_id INT REFERENCES comment(comment_id) ON DELETE CASCADE,
    reaction_type VARCHAR(20) NOT NULL
        CHECK (reaction_type IN ('Like', 'Love', 'Funny', 'Wow', 'Sad')),
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CHECK (
        (post_id IS NOT NULL AND comment_id IS NULL)
        OR
        (post_id IS NULL AND comment_id IS NOT NULL)
    )
);

CREATE TABLE game_event(
    event_id SERIAL PRIMARY KEY,
    community_id INT NOT NULL REFERENCES community(community_id) ON DELETE CASCADE,
    organizer_user_id INT NOT NULL REFERENCES user_account(user_id),
    event_name VARCHAR(150) NOT NULL,
    description TEXT, 
    start_date_time TIMESTAMP NOT NULL,
    end_date_time TIMESTAMP NOT NULL,
    max_participants INT CHECK (max_participants > 0),
    event_status VARCHAR(20) NOT NULL DEFAULT 'Scheduled'
        CHECK (event_status IN ('Scheduled', 'Ongoing', 'Completed', 'Cancelled')),
    CHECK (end_date_time > start_date_time)
);

CREATE TABLE event_registration(
    event_id INT NOT NULL REFERENCES game_event(event_id) ON DELETE CASCADE,
    user_id INT NOT NULL REFERENCES user_account(user_id) ON DELETE CASCADE,
    registered_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    registration_status VARCHAR(20) NOT NULL DEFAULT 'Registered'
        CHECK (registration_status IN ('Registered', 'Cancelled', 'Attended')),
    PRIMARY KEY(event_id, user_id)
);

CREATE TABLE report(
    report_id SERIAL PRIMARY KEY,
    reporter_user_id INT NOT NULL REFERENCES user_account(user_id),
    post_id INT REFERENCES post(post_id) ON DELETE CASCADE,
    comment_id INT REFERENCES comment(comment_id) ON DELETE CASCADE,
    reason VARCHAR(100) NOT NULL,
    details TEXT,
    report_status VARCHAR(20) NOT NULL DEFAULT 'Pending'
        CHECK (report_status IN ('Pending', 'UnderReview', 'Resolved', 'Rejected')),
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CHECK (
        (post_id IS NOT NULL AND comment_id IS NULL)
        OR
        (post_id IS NULL AND comment_id IS NOT NULL)
    )
);

CREATE TABLE moderation_action(
    action_id SERIAL PRIMARY KEY,
    report_id INT NOT NULL REFERENCES report(report_id) ON DELETE CASCADE,
    moderator_user_id INT NOT NULL REFERENCES user_account(user_id),
    action_type VARCHAR(50) NOT NULL,
    action_notes TEXT,
    action_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE user_game_preference(
    user_id INT NOT NULL REFERENCES user_account(user_id) ON DELETE CASCADE,
    game_id INT NOT NULL REFERENCES game(game_id) ON DELETE CASCADE,
    preference_type VARCHAR(30) NOT NULL DEFAULT 'Favorite'
        CHECK (preference_type IN ('Favorite', 'Played', 'WantToPlay')),
    added_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY(user_id, game_id)
);

CREATE TABLE role(
    role_id SERIAL PRIMARY KEY,
    role_name VARCHAR(50) NOT NULL UNIQUE,
    description VARCHAR(255)
);

CREATE TABLE user_role(
    user_id INT NOT NULL REFERENCES user_account(user_id) ON DELETE CASCADE,
    role_id INT NOT NULL REFERENCES role(role_id) ON DELETE CASCADE,
    assigned_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY(user_id, role_id)
);