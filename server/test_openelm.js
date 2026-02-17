
const path = require('path');

async function testOpenELM() {
    console.log("Starting OpenELM test...");
    try {
        const transformers = await import('@huggingface/transformers');
        const { pipeline, env } = transformers;

        // Configure local cache
        env.allowLocalModels = true;
        env.cacheDir = './models';
        env.localModelPath = './models';

        console.log("Loading model from ./models/Xenova/OpenELM-270M-Instruct...");
        const generator = await pipeline('text-generation', 'Xenova/OpenELM-270M-Instruct', {
            device: 'cpu'
        });

        console.log("Model loaded. Generating text...");
        const prompt = "Once upon a time";
        const output = await generator(prompt, {
            max_new_tokens: 20,
            temperature: 0.7
        });

        console.log("Test Result:");
        console.log(output[0].generated_text);
        console.log("SUCCESS: OpenELM is working!");
    } catch (error) {
        console.error("FAILURE: OpenELM test failed.");
        console.error(error);
    }
}

testOpenELM();
