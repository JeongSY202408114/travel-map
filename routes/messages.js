
const express = require('express');
const db = require('../db');

const router = express.Router();

// 한마디 등록
router.post('/:id/message', async (req, res, next) => {
    try {
        const regionId = Number(req.params.id);
        const { nickname, content } = req.body;

        if (!Number.isInteger(regionId) || regionId <= 0) {
            return res.status(400).send('잘못된 지역 번호입니다.');
        }

        if (!nickname?.trim() || !content?.trim()) {
            return res.status(400).send('별명과 한마디를 입력해 주세요.');
        }

        const [regions] = await db.query(
            'SELECT id FROM regions WHERE id = ?',
            [regionId]
        );

        if (regions.length === 0) {
            return res.status(404).send('지역을 찾을 수 없습니다.');
        }

        await db.query(
            `INSERT INTO messages
            (region_id, nickname, content)
            VALUES (?, ?, ?)`,
            [regionId, nickname.trim(), content.trim()]
        );

        res.redirect('/');

    } catch (err) {
        next(err);
    }
});

module.exports = router;

