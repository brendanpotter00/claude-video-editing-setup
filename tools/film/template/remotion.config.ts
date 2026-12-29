// The Chrome that ./setup.sh fetched through Playwright draws everything, so there is one browser and not two.
import {Config} from '@remotion/cli/config';
import {chromium} from 'playwright';
Config.setChromeMode('chrome-for-testing');
Config.setBrowserExecutable(chromium.executablePath());
Config.setChromiumOpenGlRenderer(process.platform === 'darwin' ? 'angle' : 'swangle'); // swangle draws on the processor: slow, but works without a graphics card
Config.setCachingEnabled(false);
