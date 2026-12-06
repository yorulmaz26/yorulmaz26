package com.ciftmodel.futbol;

import static org.junit.Assert.assertEquals;
import static org.junit.Assert.assertTrue;

import java.util.Arrays;
import org.junit.Test;

public class StaticExportPathsTest {

    @Test
    public void rootIsLeftToCapacitor() {
        assertTrue(StaticExportPaths.candidates("/").isEmpty());
        assertTrue(StaticExportPaths.candidates("").isEmpty());
        assertTrue(StaticExportPaths.candidates(null).isEmpty());
    }

    @Test
    public void trailingSlashMapsToDirectoryIndex() {
        assertEquals(Arrays.asList("mac/index.html"), StaticExportPaths.candidates("/mac/"));
        assertEquals(Arrays.asList("lig/takim/index.html"), StaticExportPaths.candidates("/lig/takim/"));
    }

    @Test
    public void noTrailingSlashTriesIndexThenHtml() {
        assertEquals(Arrays.asList("ayarlar/index.html", "ayarlar.html"), StaticExportPaths.candidates("/ayarlar"));
    }

    @Test
    public void fileRequestsAreLeftToCapacitor() {
        assertTrue(StaticExportPaths.candidates("/_next/static/chunks/main.js").isEmpty());
        assertTrue(StaticExportPaths.candidates("/mac/index.txt").isEmpty());
        assertTrue(StaticExportPaths.candidates("/snapshot/meta.json").isEmpty());
    }

    @Test
    public void traversalIsRejected() {
        assertTrue(StaticExportPaths.candidates("/../secret/").isEmpty());
        assertTrue(StaticExportPaths.candidates("/a/./b/").isEmpty());
        assertTrue(StaticExportPaths.candidates("/a//b/").isEmpty());
        assertTrue(StaticExportPaths.candidates("/a\\b/").isEmpty());
    }
}
