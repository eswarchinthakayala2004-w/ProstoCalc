const express = require('express');
const router = express.Router();
let pipeline;

// Initialize the pipeline
async function initializeModel() {
    if (!pipeline) {
        const transformers = await import('@huggingface/transformers');
        pipeline = transformers.pipeline;
    }
    return pipeline;
}

let generator = null;

async function getGenerator() {
    if (!generator) {
        console.log("Loading OpenELM model...");
        const transformers = await import('@huggingface/transformers');
        const { pipeline, env } = transformers;

        // Configure local cache
        env.allowLocalModels = true;
        env.cacheDir = './models';

        generator = await pipeline('text-generation', 'Xenova/OpenELM-270M-Instruct');
        console.log("OpenELM Model loaded successfully");
    }
    return generator;
}

// Initial load
getGenerator().catch(err => console.error("Error loading model:", err));

router.post('/generate', async (req, res) => {
    try {
        const { prompt } = req.body;
        if (!prompt) {
            return res.status(400).json({ error: "Prompt is required" });
        }

        const gen = await getGenerator();
        const output = await gen(prompt, {
            max_new_tokens: 150,
            temperature: 0.7,
            repetition_penalty: 1.2
        });

        res.json({ result: output[0].generated_text });
    } catch (error) {
        console.error("AI Generation Error:", error);
        res.status(500).json({ error: "Failed to generate AI response" });
    }
});

module.exports = router;
