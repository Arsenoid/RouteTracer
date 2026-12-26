create table if not exists users (
    id              bigserial primary key,
    username        varchar(255),
    date_of_birth   date,
    email           varchar(255) unique,
    tel_number      varchar(255) unique,
    experience      integer not null default 0,
    active          boolean not null default false,
    password        varchar(1000),
    created_at      timestamp
);

create table if not exists user_role (
    user_id bigint not null,
    roles   varchar(255),
    constraint fk_user_role_user foreign key (user_id) references users (id)
);

create table if not exists vehicles (
    id                 bigserial primary key,
    vin                varchar(255) unique,
    model              varchar(255),
    manufacture_year   float8,
    license_plate      varchar(255),
    fuel_type          varchar(255),
    load_capacity      float8,
    order_id           bigint,
    status             varchar(255),
    preview_image_id   bigint,
    user_id            bigint,
    created_at         timestamp,
    constraint fk_vehicles_user foreign key (user_id) references users (id)
);

create table if not exists routes (
    id                  bigserial primary key,
    start_location      varchar(255),
    end_location        varchar(255),
    distance            float8 not null,
    cargo_description   varchar(255),
    cargo_weight        float8 not null,
    payment             float8,
    order_notes         varchar(255),
    status              varchar(255),
    customer_id         bigint,
    created_at          timestamp,
    updated_at          timestamp,
    constraint fk_routes_customer foreign key (customer_id) references users (id)
);

create table if not exists orders (
    id          bigserial primary key,
    carrier_id  bigint,
    route_id    bigint unique,
    ordered_at  timestamp,
    updated_at  timestamp,
    constraint fk_orders_carrier foreign key (carrier_id) references users (id),
    constraint fk_orders_route foreign key (route_id) references routes (id)
);

create table if not exists images (
    id                   bigserial primary key,
    name                 varchar(255),
    original_file_name   varchar(255),
    size                 bigint,
    content_type         varchar(255),
    is_preview_image     boolean not null default false,
    bytes                bytea,
    vehicle_id           bigint,
    user_id              bigint unique,
    constraint fk_images_vehicle foreign key (vehicle_id) references vehicles (id),
    constraint fk_images_user foreign key (user_id) references users (id)
);
