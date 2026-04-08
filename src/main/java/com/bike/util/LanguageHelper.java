 package com.bike.util;

import jakarta.servlet.http.HttpSession;
import java.io.*;
import java.util.Properties;

public class LanguageHelper {
    public static Properties getMessages(HttpSession session) {
        String lang = (String) session.getAttribute("lang");
        if (lang == null) lang = "en";
        Properties props = new Properties();
        String fileName = "/messages_" + lang + ".properties";
        try {
            InputStream is = LanguageHelper.class.getResourceAsStream(fileName);
            if (is != null)
                props.load(new InputStreamReader(is, "UTF-8"));
        } catch (Exception e) {
            e.printStackTrace();
        }
        return props;
    }
}