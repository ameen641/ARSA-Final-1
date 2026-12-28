package ars;
import java.sql.*;
import java.util.*;
import jakarta.servlet.http.*;
import org.slf4j.*;
import org.springframework.boot.*;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.context.annotation.Bean;
import org.springframework.http.*;
import org.springframework.jdbc.core.*;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.config.annotation.web.builders.HttpSecurity;
import org.springframework.security.core.Authentication;
import org.springframework.security.core.authority.SimpleGrantedAuthority;
import org.springframework.security.core.context.*;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;
import org.springframework.security.web.SecurityFilterChain;
import org.springframework.security.web.context.HttpSessionSecurityContextRepository;
import org.springframework.security.web.csrf.*;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.server.ResponseStatusException;
@SpringBootApplication
@RestController
@RequestMapping("/api")
public class App {
  private final JdbcTemplate db;
  private final BCryptPasswordEncoder bcrypt = new BCryptPasswordEncoder();
  public App(JdbcTemplate db) { this.db = db; }
  public static void main(String[] args) { SpringApplication.run(App.class, args); }
  @Bean SecurityFilterChain security(HttpSecurity http) throws Exception {
    return http.csrf(c -> c.csrfTokenRepository(CookieCsrfTokenRepository.withHttpOnlyFalse())
            .csrfTokenRequestHandler(new CsrfTokenRequestAttributeHandler()))
        .authorizeHttpRequests(a -> a.requestMatchers("/api/csrf", "/api/login", "/error").permitAll()
            .requestMatchers("/api/student/**").hasRole("STUDENT")
            .requestMatchers("/api/lecturer/**").hasRole("LECTURER")
            .requestMatchers("/api/registrar/**").hasRole("REGISTRAR")
            .requestMatchers("/api/auditor/**").hasRole("AUDITOR")
            .anyRequest().authenticated())
        .logout(l -> l.logoutUrl("/api/logout").logoutSuccessHandler(new org.springframework.security.web.authentication.logout.HttpStatusReturningLogoutSuccessHandler()))
        .build();
  }
  private List<Map<String,Object>> query(String proc, Object arg) {
    return db.execute((Connection con) -> {
      try (CallableStatement s = con.prepareCall("{call ars_owner." + (proc.equals("security_log") ? "" : "ars_api.") + proc + "(?,?)}")) {
        s.setObject(1, arg); s.registerOutParameter(2, -10); s.execute();
        try (ResultSet r = (ResultSet) s.getObject(2)) {
          List<Map<String,Object>> rows = new ArrayList<>();
          var m = new ColumnMapRowMapper();
          while (r.next()) rows.add(m.mapRow(r, rows.size()));
          return rows;
        }
      }
    });
  }
  private void call(String proc, Object... args) {
    String marks = String.join(",", Collections.nCopies(args.length, "?"));
    db.update("{call ars_owner.ars_api." + proc + "(" + marks + ")}", args);
  }
  private long uid(Authentication a) { return Long.parseLong(a.getName()); }
  record Login(String username, String password) {}
  record Grade(Double grade) {}
  record Change(long enrollmentId, double grade, String reason) {}
  @GetMapping("/csrf") CsrfToken csrf(CsrfToken t) { return t; }
  @PostMapping("/login") Map<String,String> login(@RequestBody Login in, HttpServletRequest req, HttpServletResponse res) {
    var rows = query("get_login", in.username());
    boolean ok = !rows.isEmpty() && in.password() != null
        && bcrypt.matches(in.password(), (String) rows.get(0).get("PASSWORD_HASH"));
    call("login_result", in.username(), ok ? 1 : 0);
    if (!ok) throw new ResponseStatusException(HttpStatus.UNAUTHORIZED);
    String role = (String) rows.get(0).get("APP_ROLE");
    var ctx = SecurityContextHolder.createEmptyContext();
    ctx.setAuthentication(new UsernamePasswordAuthenticationToken(rows.get(0).get("USER_ID").toString(), null,
        List.of(new SimpleGrantedAuthority("ROLE_" + role))));
    req.getSession(); req.changeSessionId();
    new HttpSessionSecurityContextRepository().saveContext(ctx, req, res);
    return Map.of("role", role);
  }
  @GetMapping("/student/grades") Object grades(Authentication a) { return query("my_grades", uid(a)); }
  @GetMapping("/lecturer/roster") Object roster(Authentication a) { return query("my_roster", uid(a)); }
  @PutMapping("/lecturer/enrollments/{id}") void grade(Authentication a, @PathVariable long id, @RequestBody Grade g) { call("set_grade", uid(a), id, g.grade()); }
  @PostMapping("/lecturer/sections/{id}/submit") void submit(Authentication a, @PathVariable long id) { call("submit_section", uid(a), id); }
  @PostMapping("/registrar/sections/{id}/publish") void publish(Authentication a, @PathVariable long id) { call("publish_section", uid(a), id); }
  @PostMapping("/registrar/changes") void request(Authentication a, @RequestBody Change c) { call("request_change", uid(a), c.enrollmentId(), c.grade(), c.reason()); }
  @PostMapping("/registrar/changes/{id}/approve") void approve(Authentication a, @PathVariable long id) { call("approve_change", uid(a), id); }
  @GetMapping("/auditor/grades") Object audit(Authentication a) { return query("audit_log", uid(a)); }
  @GetMapping("/auditor/logins") Object logins(Authentication a) { return query("security_log", uid(a)); }
  @ExceptionHandler(org.springframework.dao.DataAccessException.class)
  ResponseEntity<Map<String,String>> dbError(Exception e) {
    String ref = UUID.randomUUID().toString();
    LoggerFactory.getLogger(App.class).warn(ref, e);
    return ResponseEntity.badRequest().body(Map.of("error", "Request refused", "id", ref));
  }
}
