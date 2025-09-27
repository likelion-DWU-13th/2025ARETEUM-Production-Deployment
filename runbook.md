# 운영 런북 (Runbook)

운영 기간: 2025-09-30 ~ 2025-10-02  
SLO: 가용성 99.5%, 에러율 < 1%  

---

## 1. 공통 구조
- **서비스 도메인:** https://dwu-festival2025.com  
- **인프라:** AWS EC2 (t3.small), RDS MySQL(db.t3.micro), Docker Compose  
- **배포 전략:**  
  - `main` → Production (80/443)  
  - `develop` → Staging (8081)  
- **로그 위치:**  
  - Backend: `/srv/2025ARETEUM-Production-Deployment/logs/app.log`  
  - Nginx: `/var/log/nginx/access.log`, `/var/log/nginx/error.log`  

---

## 2. 장애 대응 프로세스

### 2.1 현상 → 확인
- **증상:** 페이지 접속 불가 / 500 에러 / DB 연결 실패  
- **확인 방법:**  
  ```bash
  curl -I https://dwu-festival2025.com
  docker-compose ps
  tail -f logs/app.log
  tail -f /var/log/nginx/error.log
  curl -s https://dwu-festival2025.com/actuator/health
### 2.2 임시 조치
- **Backend 재시작**
  ```bash
  cd /srv/2025ARETEUM-Production-Deployment
  docker-compose restart backend
- **Frontend 정적 파일 리로드**
  ```bash
  docker-compose exec nginx nginx -s reload

- **DB 문제 시**
  - RDS 콘솔 → 연결 상태 확인  
  - 즉시 스냅샷 복구 가능 여부 확인  

---

### 2.3 근본 원인 분석
- DB Connection Pool 고갈? → `app.log` WARN 확인  
- 과부하? → CloudWatch CPU/Mem 지표 확인  
- 네트워크? → `ping`, `traceroute` 확인  

---

## 3. RDS 복구 절차
1. AWS RDS 콘솔 접속  
2. **스냅샷 복원** (운영 DB 인스턴스 → 새 인스턴스로)  
3. Security Group 동일하게 적용  
4. `.env`의 `DB_HOST` 수정 후 재배포  

---

## 4. EC2 복구 절차
1. EC2 인스턴스 상태 확인 (콘솔)  
2. 필요 시 **AMI 스냅샷 복원**  
3. Elastic IP 재연결  
4. Docker Compose 재시작  

---

## 5. DNS/Cloudflare 롤백
- Cloudflare → DNS 레코드 Proxy 해제 (“회색 구름” 모드)  
- 캐싱 이슈 시: Cloudflare → **Caching → Purge Everything**  

---

## 6. 부하 테스트 (사전 점검)
- 실행:
  ```bash
  k6 run loadtest.js
- 목표:  
  - 응답속도 p95 < 300ms  
  - 에러율 < 1%  
- 장애 상황 재현 시 로그와 함께 기록

