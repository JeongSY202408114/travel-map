
const express = require("express");
const path = require("path");
const db = require("./db");
const regions = require("./data/regions");

const app = express();
const PORT = 3000;

// EJS 설정
app.set("view engine", "ejs");
app.set("views", path.join(__dirname, "views"));

// 미들웨어
app.use(express.urlencoded({ extended: true }));
app.use(express.static(path.join(__dirname, "public")));

// 전국 지도 이미지
const MAP_IMAGE_URL = "/images/national_travel_photo_map.png";

// 데이터베이스 테이블 생성
async function createTables() {

  // 사진 테이블
  await db.query(`
    CREATE TABLE IF NOT EXISTS region_photos (
      id INT AUTO_INCREMENT PRIMARY KEY,
      region_slug VARCHAR(50) NOT NULL,
      city VARCHAR(100) NOT NULL,
      image_url TEXT NOT NULL,
      created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
    )
  `);

  // 기존 사진 테이블의 예전 코멘트 컬럼 제거
  await db.query(`
    ALTER TABLE region_photos
    DROP COLUMN photo_comment
  `).catch(err => {
    if (err.code !== "ER_CANT_DROP_FIELD_OR_KEY") {
      throw err;
    }
  });

  // 사진별 코멘트 테이블
  await db.query(`
    CREATE TABLE IF NOT EXISTS photo_comments (
      id INT AUTO_INCREMENT PRIMARY KEY,
      photo_id INT NOT NULL,
      nickname VARCHAR(50) NOT NULL,
      content VARCHAR(500) NOT NULL,
      FOREIGN KEY (photo_id)
        REFERENCES region_photos(id)
        ON DELETE CASCADE
    ) ENGINE=InnoDB
  `);

  // 기존 한 줄 추억 테이블 삭제
  await db.query(`DROP TABLE IF EXISTS memories`);
}

// 전국 지도
app.get("/", async (req, res) => {
  try {
    const [photos] = await db.query(`
      SELECT region_slug, image_url
      FROM region_photos
      ORDER BY created_at DESC
    `);

    // 지역별 가장 최근 사진 선택
    const representativePhotos = {};

    for (const photo of photos) {
      if (!representativePhotos[photo.region_slug]) {
        representativePhotos[photo.region_slug] = photo.image_url;
      }
    }

    res.render("index", {
      regions,
      representativePhotos,
      mapImageUrl: MAP_IMAGE_URL
    });

  } catch (err) {
    console.error(err);
    res.status(500).send("전국 지도 페이지를 불러오지 못했습니다.");
  }
});

// 지역 상세 페이지
app.get("/:regionSlug", async (req, res, next) => {
  const region = regions.find(
    item => item.slug === req.params.regionSlug
  );

  if (!region) return next();

  try {
    const [photos] = await db.query(
      `SELECT * FROM region_photos
       WHERE region_slug = ?
       ORDER BY created_at DESC`,
      [region.slug]
    );

    // 사진별 코멘트 가져오기
    if (photos.length > 0) {
      const photoIds = photos.map(photo => photo.id);

      const placeholders = photoIds.map(() => "?").join(",");

      const [comments] = await db.query(
        `SELECT id, photo_id, nickname, content
         FROM photo_comments
         WHERE photo_id IN (${placeholders})
         ORDER BY id ASC`,
        photoIds
      );

      // 각 사진에 코멘트 연결
      for (const photo of photos) {
        photo.comments = comments.filter(
          comment => comment.photo_id === photo.id
        );
      }
    }

    res.render("region", {
      region,
      photos
    });

  } catch (err) {
    console.error(err);
    res.status(500).send("지역 정보를 불러오지 못했습니다.");
  }
});

// 사진 URL 등록
app.post("/:regionSlug/photo", async (req, res) => {
  const region = regions.find(
    item => item.slug === req.params.regionSlug
  );

  if (!region) {
    return res.status(404).send("지역을 찾을 수 없습니다.");
  }

  const { city, image_url } = req.body;

  if (!city || !image_url) {
    return res.status(400).send("지역명과 이미지 주소를 입력해 주세요.");
  }

  try {
    const url = new URL(image_url);

    if (url.protocol !== "https:" && url.protocol !== "http:") {
      return res.status(400).send("올바른 이미지 주소를 입력해 주세요.");
    }

    await db.query(
      `INSERT INTO region_photos
       (region_slug, city, image_url)
       VALUES (?, ?, ?)`,
      [
        region.slug,
        city.trim(),
        image_url.trim()
      ]
    );

    res.redirect("/" + region.slug);

  } catch (err) {
    console.error(err);
    res.status(400).send("이미지 주소를 확인해 주세요.");
  }
});

// 사진별 코멘트 등록
app.post("/:regionSlug/photo/:photoId/comment", async (req, res) => {
  const region = regions.find(
    item => item.slug === req.params.regionSlug
  );

  if (!region) {
    return res.status(404).send("지역을 찾을 수 없습니다.");
  }

  const { nickname, content } = req.body;
  const photoId = Number(req.params.photoId);

  if (!nickname || !content) {
    return res.status(400).send("닉네임과 추억을 입력해 주세요.");
  }

  if (!Number.isInteger(photoId) || photoId <= 0) {
    return res.status(400).send("잘못된 사진 번호입니다.");
  }

  try {
    // 해당 사진이 이 지역에 있는지 확인
    const [photos] = await db.query(
      `SELECT id FROM region_photos
       WHERE id = ? AND region_slug = ?`,
      [photoId, region.slug]
    );

    if (photos.length === 0) {
      return res.status(404).send("사진을 찾을 수 없습니다.");
    }

    // 코멘트 저장
    await db.query(
      `INSERT INTO photo_comments
       (photo_id, nickname, content)
       VALUES (?, ?, ?)`,
      [
        photoId,
        nickname.trim(),
        content.trim()
      ]
    );

    res.redirect("/" + region.slug);

  } catch (err) {
    console.error(err);
    res.status(500).send("코멘트를 등록하지 못했습니다.");
  }
});

// 사진 삭제
app.post("/:regionSlug/photo/:photoId/delete", async (req, res) => {
  const region = regions.find(
    item => item.slug === req.params.regionSlug
  );

  if (!region) {
    return res.status(404).send("지역을 찾을 수 없습니다.");
  }

  try {
    // 사진 삭제 시 연결된 코멘트도 자동 삭제됨
    await db.query(
      `DELETE FROM region_photos
       WHERE id = ? AND region_slug = ?`,
      [req.params.photoId, region.slug]
    );

    res.redirect("/" + region.slug);

  } catch (err) {
    console.error(err);
    res.status(500).send("사진을 삭제하지 못했습니다.");
  }
});

// 없는 주소
app.use((req, res) => {
  res.status(404).send("페이지를 찾을 수 없습니다.");
});

// 서버 실행
async function startServer() {
  try {
    await createTables();

    app.listen(PORT, () => {
      console.log(`Server running at http://localhost:${PORT}`);
    });

  } catch (err) {
    console.error("서버 실행 실패:", err);
  }
}

startServer();

