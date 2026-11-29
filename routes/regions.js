
const express = require('express');
const multer = require('multer');
const path = require('path');
const fs = require('fs');
const crypto = require('crypto');
const db = require('../db');

const router = express.Router();

// 사진 저장 폴더
const uploadDir = path.join(__dirname, '../uploads');

if (!fs.existsSync(uploadDir)) {
    fs.mkdirSync(uploadDir, { recursive: true });
}

// 사진 저장 설정
const storage = multer.diskStorage({
    destination: (req, file, cb) => {
        cb(null, uploadDir);
    },

    filename: (req, file, cb) => {
        const ext = path.extname(file.originalname).toLowerCase();
        cb(null, crypto.randomUUID() + ext);
    }
});

// 사진 업로드 설정
const upload = multer({
    storage: storage,
    limits: {
        fileSize: 5 * 1024 * 1024
    },
    fileFilter: (req, file, cb) => {
        if (file.mimetype.startsWith('image/')) {
            cb(null, true);
        } else {
            cb(new Error('이미지 파일만 업로드할 수 있습니다.'));
        }
    }
});

// 지역 목록 조회
router.get('/', async (req, res, next) => {
    try {
        const [regions] = await db.query(
            'SELECT * FROM regions ORDER BY id'
        );

        const [messages] = await db.query(`
            SELECT
                messages.*,
                regions.name AS region_name
            FROM messages
            JOIN regions
            ON messages.region_id = regions.id
            ORDER BY messages.created_at DESC
        `);

        res.render('index', {
            regions: regions,
            messages: messages
        });

    } catch (err) {
        next(err);
    }
});

// 지역 사진 등록 및 교체
router.post('/:id/photo', upload.single('photo'), async (req, res, next) => {
    try {
        const regionId = Number(req.params.id);

        if (!Number.isInteger(regionId) || regionId <= 0) {
            return res.status(400).send('잘못된 지역 번호입니다.');
        }

        if (!req.file) {
            return res.status(400).send('사진을 선택해 주세요.');
        }

        const [rows] = await db.query(
            'SELECT image_path FROM regions WHERE id = ?',
            [regionId]
        );

        if (rows.length === 0) {
            fs.unlinkSync(req.file.path);
            return res.status(404).send('지역을 찾을 수 없습니다.');
        }

        const imagePath = '/uploads/' + req.file.filename;
        const oldPath = rows[0].image_path;

        await db.query(
            'UPDATE regions SET image_path = ? WHERE id = ?',
            [imagePath, regionId]
        );

        // 기존 사진 삭제
        if (oldPath) {
            const oldFile = path.join(uploadDir, path.basename(oldPath));

            if (fs.existsSync(oldFile)) {
                fs.unlinkSync(oldFile);
            }
        }

        res.redirect('/');

    } catch (err) {
        if (req.file && fs.existsSync(req.file.path)) {
            fs.unlinkSync(req.file.path);
        }

        next(err);
    }
});

module.exports = router;

